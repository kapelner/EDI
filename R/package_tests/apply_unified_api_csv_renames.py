#!/usr/bin/env python3
"""Rename the old procedure names in stored CSVs under R/package_tests (v1.1.0-TODO-299, unified_procedure_api.md
Phase 3, plan TODO-9), so rows written before the unified verbs keep matching the rows the migrated scripts write.

Two maps, applied in this order:
  1. R/EDI/inst/extdata/unified_api_csv_column_rename_map.csv (InferenceSuite / SimulationFramework output): header
     renames (old_column -> new_column) and, for "SimulationFramework results", the inference_type value map.
  2. R/package_tests/unified_api_csv_value_rename_map.csv (this folder's own outputs): the comprehensive harness's
     procedure labels (function_run), e.g. compute_rand_two_sided_pval(delta=0.5) -> compute_pval:randomization(delta=0.5).
     comprehensive_procedure_labels.R reads the same map.

Which columns are renamed is fixed per file (TARGETS below); nothing else in a row changes. Comprehensive result files
(comprehensive_tests_results_nc_*.csv) also get their `id` key relabelled and their `case_id` recomputed with
comprehensive_tests.R's build_comprehensive_case_id() (checked against the stored id first: a row whose stored case_id
does not reproduce is relabelled as text instead). Files are rewritten through a temporary file and an atomic rename;
re-running is a no-op (new labels map to themselves).

Usage (repo root):
  python3 R/package_tests/apply_unified_api_csv_renames.py [--dry-run] [--results] [FILE ...]
    no FILE   : every target below that exists; --results adds the large comprehensive_tests_results_nc_*.csv
                (gitignored, several GB, about 10 minutes)
    --dry-run : count the cells that would change, write nothing
"""
import csv, glob, math, os, re, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.normpath(os.path.join(HERE, '..', '..'))
VALUE_MAP = os.path.join(HERE, 'unified_api_csv_value_rename_map.csv')
COLUMN_MAP = os.path.join(REPO, 'R', 'EDI', 'inst', 'extdata', 'unified_api_csv_column_rename_map.csv')
csv.field_size_limit(sys.maxsize)

# file (relative to this folder) -> {column: how}; how is "label" (whole cell, `||`-joined parts too) or "text"
# (every old label token inside the cell: regular expressions, `|`-joined keys).
TARGETS = {
	'comprehensive_coverage_attempt_summary.csv': {'function_run': 'label'},
	'comprehensive_results_audit_baseline.csv': {'key': 'text', 'function_run': 'label'},
	'comprehensive_suite_na_audit.csv': {'function_run': 'label'},
	'comprehensive_tests_power.csv': {'function_run': 'label'},
	'comprehensive_tests_size.csv': {'function_run': 'label'},
	'comprehensive_tests_coverage.csv': {'function_run': 'label'},
	'comprehensive_tests_mse.csv': {'function_run': 'label'},
	'path_audits_nonestimability_defaults.csv': {'function_run': 'label'},
	'path_audits_regression_allowlist.csv': {'column_regex': 'text'},
	'stale_ok_row_rules.csv': {'function_run': 'label'},
}
RESULTS_GLOB = 'comprehensive_tests_results_nc_*.csv'
RESULTS_COLUMNS = {'function_run': 'label', 'id': 'label'}


def read_value_map(path=VALUE_MAP):
	rows = list(csv.DictReader(open(path, newline='')))
	labels = {r['old']: r['new'] for r in rows if r['kind'] == 'label'}
	typed = sorted([(r['old'], r['new']) for r in rows if r['kind'] == 'label' and r['typed'].upper() == 'TRUE'],
		key=lambda x: -len(x[0]))
	types = [r['old'] for r in rows if r['kind'] == 'type_suffix']
	return labels, typed, types


LABELS, TYPED, TYPES = read_value_map()
QUAL = re.compile(r'(\([^()]*\))+$')
HYPH = sorted([t for t in TYPES if '-' in t], key=len, reverse=True)
TOKEN = re.compile(r'(?:compute|approximate)_[A-Za-z_]+(?:' + '|'.join('_' + re.escape(t) for t in HYPH) + r')?')


def relabel(s):
	"""comprehensive_relabel() (comprehensive_procedure_labels.R), for one string."""
	if not s:
		return s
	if '||' in s:
		return '||'.join(relabel(p) for p in s.split('||'))
	m = QUAL.search(s)
	qual = m.group(0) if m else ''
	base = s[:len(s) - len(qual)]
	if base in LABELS:
		return LABELS[base] + qual
	for old, new in TYPED:
		if base.startswith(old + '_') and base[len(old) + 1:] in TYPES:
			return new + (',type=' if '=' in new else ':type=') + base[len(old) + 1:] + qual
	return s


def relabel_text(s):
	"""comprehensive_relabel_text(): every old label token inside free text."""
	if not s or ('compute_' not in s and 'approximate_' not in s):
		return s
	return TOKEN.sub(lambda m: relabel(m.group(0)), s)


# ---- comprehensive_tests.R's case id -----------------------------------------------------------------
def _r_mod(x1, x2):
	# R's `%%` on doubles (arithmetic.c myfmod): the products below exceed 2^53, so the checksum depends on
	# double rounding exactly as R computes it.
	q = x1 / x2
	tmp = x1 - math.floor(q) * x2
	q = math.floor(tmp / x2)
	return tmp - q * x2


def stable_text_checksum(text):
	h = 2166136261.0
	for b in text.encode('utf-8'):
		h = _r_mod(h * 16777619.0 + float(b), 4294967296.0)
	out = ''
	for _ in range(8):
		nib = _r_mod(h, 16.0)
		out = '0123456789abcdef'[int(nib)] + out
		h = math.floor(h / 16.0)
	return out


def sanitize_case_id_part(value):
	v = re.sub(r'[^A-Za-z0-9]+', '_', value)
	v = re.sub(r'_+', '_', v)
	v = re.sub(r'^_|_$', '', v)
	return v if v else 'NA'


def r_format_prob(p):
	# format() of the two allocations the harness uses (0.5 is not written into the key)
	x = float(p)
	return ('%.15g' % x)


def design_key_label(design, prob_T):
	try:
		p = float(prob_T) if prob_T not in ('', 'NA') else 0.5
	except ValueError:
		p = 0.5
	if design in ('', 'NA') or p == 0.5:
		return design
	return '%s@prob_T=%s' % (design, r_format_prob(p))


def build_case_id(dataset, response, design, inference, function_run, prob_T):
	signature = '||'.join([dataset, response, design_key_label(design, prob_T), inference, function_run])
	prefix = '__'.join(['comprehensive_tests', sanitize_case_id_part(response), sanitize_case_id_part(design),
		sanitize_case_id_part(function_run)])[:120]
	return prefix + '_' + stable_text_checksum(signature)


# ---- the InferenceSuite / SimulationFramework column map (agent A's) --------------------------------
def read_column_map(path=COLUMN_MAP):
	if not os.path.exists(path):
		return {}, {}
	headers, values = {}, {}
	for r in csv.DictReader(open(path, newline='')):
		old, new, source = r['old_column'], r['new_column'], r['source']
		if not ('results' in source or 'summarize' in source):
			continue  # argument renames, not CSV columns
		if old and new and old != new:
			headers[old] = new
		if r['value_map'] and old:
			pairs = [p.split('->', 1) for p in r['value_map'].split('|') if '->' in p]
			values[new or old] = {a: b for a, b in pairs}
	return headers, values


COL_HEADERS, COL_VALUES = read_column_map()


def _records(fh):
	"""Yield (raw_text, fields) per CSV record, keeping the raw text so unchanged records are written back as read."""
	buf = []
	def lines():
		for line in fh:
			buf.append(line)
			yield line
	reader = csv.reader(lines())
	for fields in reader:
		raw = ''.join(buf)
		buf.clear()
		yield raw, fields


def _field(value, was_quoted):
	if was_quoted or any(c in value for c in ',"\n\r'):
		return '"' + value.replace('"', '""') + '"'
	return value


def _edit_raw(raw, old_fields, new_fields):
	"""Replace the changed fields inside the raw record text; None when the edit is ambiguous."""
	out = raw
	for o, n in zip(old_fields, new_fields):
		if o == n:
			continue
		hits = old_fields.count(o)
		pat = re.compile(r'(?:(?<=^)|(?<=,))("?)' + re.escape(o) + r'\1(?=,|\r?\n|$)')
		found = pat.findall(out)
		if len(found) != hits or hits != 1:
			return None
		out = pat.sub(lambda m: _field(n, m.group(1) == '"'), out, count=1)
	return out


def rewrite(path, columns, results=False, dry=False):
	changed = 0
	src = open(path, newline='')
	recs = _records(src)
	try:
		raw_header, header = next(recs)
	except StopIteration:
		src.close()
		return 0
	new_header = [COL_HEADERS.get(h, h) for h in header]
	idx = {h: i for i, h in enumerate(header)}
	nidx = {h: i for i, h in enumerate(new_header)}
	plan = [(idx[c], relabel if how == 'label' else relabel_text) for c, how in columns.items() if c in idx]
	value_plan = [(nidx[c], m) for c, m in COL_VALUES.items() if c in nidx]
	cid = idx.get('case_id') if results else None
	need = ['dataset', 'response_type', 'design', 'inference_class', 'function_run']
	can_rebuild = results and all(c in idx for c in need)
	out = None
	if not dry:
		fd, tmp = tempfile.mkstemp(prefix='.rename-', suffix='.csv', dir=os.path.dirname(path))
		out = open(fd, 'w', newline='')
	quote_all = raw_header.startswith('"')
	writer = csv.writer(out, quoting=csv.QUOTE_ALL if quote_all else csv.QUOTE_MINIMAL, lineterminator='\n') if out else None
	if new_header != header:
		changed += 1
		head_out = _edit_raw(raw_header, header, new_header)
		if head_out is None and writer is not None:
			import io
			b = io.StringIO(); csv.writer(b, quoting=csv.QUOTE_ALL if quote_all else csv.QUOTE_MINIMAL, lineterminator='\n').writerow(new_header); head_out = b.getvalue()
	else:
		head_out = raw_header
	if out is not None:
		out.write(head_out)
	mismatch = rewritten = 0
	for raw, row in recs:
		orig = list(row)
		for i, fn in plan:
			if i < len(row):
				row[i] = fn(row[i])
		for i, m in value_plan:
			if i < len(row) and row[i] in m:
				row[i] = m[row[i]]
		if cid is not None and cid < len(row) and row[cid] and can_rebuild:
			g = lambda c: orig[idx[c]] if idx[c] < len(orig) else ''
			pr = g('prob_T') if 'prob_T' in idx else '0.5'
			old_id = build_case_id(g('dataset'), g('response_type'), g('design'), g('inference_class'), g('function_run'), pr)
			if old_id == orig[cid]:
				row[cid] = build_case_id(g('dataset'), g('response_type'), g('design'), g('inference_class'),
					row[idx['function_run']], pr)
			else:
				mismatch += 1
				row[cid] = relabel_text(row[cid])
		if row == orig:
			if out is not None:
				out.write(raw)
			continue
		changed += 1
		edited = _edit_raw(raw, orig, row)
		if edited is None:
			rewritten += 1
			if out is not None:
				writer.writerow(row)
		elif out is not None:
			out.write(edited)
	src.close()
	if out is not None:
		out.close()
		if changed:
			os.replace(tmp, path)
		else:
			os.unlink(tmp)
	print('%s: %d row(s)/header cell(s) changed%s%s%s' % (os.path.relpath(path, REPO), changed,
		' (dry run)' if dry else '', ', %d case_id(s) not reproducible, relabelled as text' % mismatch if mismatch else '',
		', %d record(s) re-serialized' % rewritten if rewritten else ''))
	return changed


def main(argv):
	dry = '--dry-run' in argv
	results = '--results' in argv
	files = [a for a in argv if not a.startswith('--')]
	jobs = []
	if files:
		for f in files:
			rel = os.path.relpath(os.path.abspath(f), HERE)
			is_results = re.match(r'comprehensive_tests_results_nc_.*\.csv$', os.path.basename(f)) is not None
			jobs.append((f, RESULTS_COLUMNS if is_results else TARGETS.get(rel, {}), is_results))
	else:
		jobs = [(os.path.join(HERE, f), cols, False) for f, cols in TARGETS.items() if os.path.exists(os.path.join(HERE, f))]
		if results:
			jobs += [(f, RESULTS_COLUMNS, True) for f in sorted(glob.glob(os.path.join(HERE, RESULTS_GLOB)))]
	for f, cols, is_results in jobs:
		if not cols and not COL_HEADERS:
			print('%s: no rename target, skipped' % f)
			continue
		rewrite(f, cols, results=is_results, dry=dry)


if __name__ == '__main__':
	main(sys.argv[1:])
