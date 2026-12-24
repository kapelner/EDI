#!/usr/bin/env Rscript
# v1.0.7-TODO-244: Wald standard errors of the KK mixed-model classes (model, default CR1 / CR2, one-step and refitted
# pair jackknife) on fresh KK14 data sets. Uses the installed EDI. One RDS row per fit; no summary is printed.
# Rscript probe_kk_mixed_model_se_comparison.R <out.rds> <minutes> <reps> <classes,comma> "<n:sd:alt:sparse;...>" <reps with refits>
# e.g. ... out.rds 10 100 InferenceOrdinalKKGLMM,InferenceCountKKGLMM "100:0:0:0;100:2:1:0" 100
# sd = random-intercept SD, alt = 1 for the alternative, sparse = 1 for a rare ordinal level / low counts.
suppressMessages(library(EDI)); set_num_cores(1L); NS=getNamespace("EDI")
rtype=function(k) if(grepl("Contin",k))"continuous" else if(grepl("Incid",k))"incidence" else if(grepl("Prop",k))"proportion" else if(grepl("Count",k))"count" else if(grepl("Ordinal",k))"ordinal" else "survival"
gen=function(k,seed,n,sd,bt,sparse=FALSE){
 set.seed(seed); x=data.frame(x1=rnorm(n),x2=rnorm(n)); rt=rtype(k)
 d=DesignSeqOneByOneKK14$new(n=n,response_type=rt,seed=seed,verbose=FALSE)
 for(i in 1:n) d$add_one_subject_to_experiment_and_assign(x[i,,drop=FALSE])
 g=as.integer(factor(d$get_matching_cluster_ids())); w=as.numeric(d$get_w()); if(any(w<0)) w=(w+1)/2
 eta=.4*x$x1-.3*x$x2+rnorm(max(g),sd=sd)[g]+bt*w
 lat=function() if(grepl("Probit",k)) rnorm(n) else if(grepl("Cauchit",k)) rcauchy(n) else if(grepl("Cloglog",k)) log(rexp(n)) else rlogis(n)
 cuts=if(sparse) c(-1.5,.2,2,4) else c(-.65,.7)
 y=switch(rt,continuous=eta+rnorm(n),incidence=rbinom(n,1,plogis(eta)),proportion={m=plogis(eta);pmin(pmax(rbeta(n,5*m,5*(1-m)),1e-3),1-1e-3)},
  count=rpois(n,exp((if(sparse)-2 else .45)+eta)),ordinal=findInterval(eta+lat(),cuts)+1L,survival=exp(1+eta+.7*log(rexp(n))))
 if(rt=="survival"){cc=rexp(n,.05);ev=y<=cc; d$add_all_subject_responses(ifelse(ev,y,NA),ifelse(ev,NA,cc),ifelse(ev,NA,Inf))}else d$add_all_subject_responses(y)
 list(d=d,g=g,w=w)}
ord_ok=function(f,cap) !is.null(f)&&isTRUE(f$converged)&&is.finite(f$b[1])&&abs(f$b[1])<=cap
# per deletion unit: refit and one-step estimates
REFIT=TRUE; FULL=FALSE
dels=function(k,inf,p){
 cv=p$cached_values; ctx=cv$likelihood_test_context; fit=p$cached_mod; est=as.numeric(cv$beta_hat_T); cap=p$max_abs_reasonable_coef; if(is.null(cap))cap=1e4
 os=function(sp,j){ if(is.null(sp)||isFALSE(sp$available)||is.null(sp$bread)) return(NA_real_); i=match(j,sp$param_idx); if(is.na(i))return(NA_real_); est+sum(sp$bread[i,]*colSums(as.matrix(sp$score_g)))}
 tc=function(e) tryCatch(e,error=function(z)NULL)
 loop=function(ids,f) t(vapply(ids,f,numeric(2)))
 if(k=="InferenceOrdinalKKGLMM"){ X=ctx$X;y=ctx$y;g=ctx$group_id;pr=ctx$start
  return(loop(unique(g),function(u){s=g!=u; if(length(unique(y[s]))!=ctx$K)return(c(NA,NA))
   f=NULL; if(REFIT&&!FULL) f=tc(NS$fast_ordinal_clmm_cpp(X[s,,drop=F],y[s],g[s],ctx$K,0L,estimate_only=TRUE,warm_start_params=pr,warm_start_fisher_info=fit$fisher_information,n_gh=20L,variance_multistart=FALSE))
   if(REFIT&&(FULL||!ord_ok(f,cap)||abs(f$b[1]-est)>.6||f$log_sigma>2)) f=tc(NS$fast_ordinal_glmm_cpp(X[s,,drop=F],y[s],g[s],ctx$K,0L,estimate_only=TRUE,warm_start_params=pr,warm_start_fisher_info=fit$fisher_information,optimization_alg=p$optimization_alg))
   if(!is.null(f)&&is.null(f$hit_iteration_cap)) f$hit_iteration_cap=FALSE
   c(if(ord_ok(f,cap)&&isFALSE(f$hit_iteration_cap)&&f$log_sigma<8-1e-4)f$b[1] else NA, os(tc(NS$ordinal_glmm_cluster_sandwich_parts_cpp(X[s,,drop=F],as.numeric(y[s]),g[s],pr,ctx$K,20L,8)),ctx$j_treat))}))}
 if(grepl("KKCLMM",k)){ X=p$clmm_X_for_rcpp(); lv=sort(unique(p$y));K=length(lv);y=match(p$y,lv);g=as.integer(p$clmm_group_id());pr=as.numeric(fit$params);lk=p$clmm_link()
  return(loop(unique(g),function(u){s=g!=u; if(length(unique(y[s]))!=K)return(c(NA,NA))
   ff=function(ms)tc(NS$fast_ordinal_clmm_cpp(X[s,,drop=F],y[s],g[s],K,0L,link=lk,estimate_only=TRUE,warm_start_params=pr,warm_start_fisher_info=fit$fisher_information,eps_g=p$clmm_eps_g,n_gh=NS$KK_CLMM_N_GH,variance_multistart=ms))
   f=if(REFIT)ff(FULL); if(REFIT&&!FULL&&(!ord_ok(f,cap)||abs(f$b[1]-est)>.6||f$log_sigma>2))f=ff(TRUE)
   c(if(ord_ok(f,cap))f$b[1] else NA, os(tc(NS$fast_ordinal_clmm_sandwich_parts_cpp(X[s,,drop=F],y[s],g[s],K,pr,link=lk,n_gh=NS$KK_CLMM_N_GH)),K))}))}
 if(k=="InferenceCountKKGLMM"){X=ctx$X;y=ctx$y;g=ctx$group_id;pr=ctx$start;j=ctx$j_treat
  return(loop(unique(g),function(u){s=g!=u
   f=if(REFIT)tc(NS$fast_poisson_glmm_cpp(X[s,,drop=F],y[s],g[s],j-1L,estimate_only=TRUE,warm_start_params=pr,warm_start_fisher_info=fit$fisher_information,optimization_alg=p$optimization_alg))
   c(if(!is.null(f)&&isTRUE(f$converged)&&abs(f$b[j])<=cap)f$b[j] else NA, NA)}))}
 if(k=="InferenceContinKKGLMM"){X=ctx$X;y=ctx$y;g=ctx$group_id;j=ctx$j_treat;q=ncol(X)
  return(loop(unique(g),function(u){s=g!=u; f=tc(NS$fast_gaussian_lmm_cpp(X[s,,drop=F],y[s],g[s],estimate_only=TRUE,warm_start_params=ctx$start,maxit=300L,eps_g=1e-6,optimization_alg=p$optimization_alg))
   b=tc(NS$fast_gaussian_lmm_gls_cpp(X[s,,drop=F],y[s],g[s],ctx$start[q+1],ctx$start[q+2]))
   c(if(!is.null(f)&&isTRUE(f$converged))f$b[j] else NA, if(is.null(b))NA else b[j])}))}
 if(k=="InferenceSurvivalGLMMWeibullFrailtyNormalOneLik"){X=as.matrix(ctx$X);y=ctx$y;dd=ctx$dead;g=as.integer(ctx$group_id);pr=as.numeric(fit$params)
  return(loop(unique(g),function(u){s=g!=u;f=tc(NS$fast_weibull_frailty_cpp(X[s,,drop=F],y[s],dd[s],g[s],estimate_only=TRUE,warm_start_params=pr,optimization_alg=p$optimization_alg))
   c(if(ord_ok(f,cap))f$b[1] else NA, os(tc(NS$weibull_frailty_cluster_sandwich_parts_cpp(X[s,,drop=F],y[s],dd[s],g[s],pr,NS$KK_WEIBULL_FRAILTY_N_GH)),1L))}))}
 if(k=="InferencePropKKGLMM"){d=ctx$d;j=ctx$j_T;pr=ctx$start;nd=if(isTRUE(d$has_discordant))nrow(d$X_disc) else 0;gc=as.integer(d$group_conc)
  us=c(-seq_len(nd),unique(gc))
  return(loop(us,function(u){sd=setdiff(seq_len(nd),-u);s=if(u<0)rep(TRUE,length(gc)) else gc!=u; Xd=if(nd)d$X_disc[sd,,drop=F] else d$X_disc; yd=if(nd)d$y_disc[sd] else d$y_disc
   f=tc(NS$fast_clogit_plus_glmm_cpp(X_disc_r=Xd,y_disc_r=yd,X_conc_r=d$X_conc[s,,drop=F],y_conc_r=d$y_conc[s],group_conc_r=match(gc[s],unique(gc[s])),has_discordant=d$has_discordant,has_concordant=d$has_concordant,warm_start_params=pr,max_abs_log_sigma=p$max_abs_log_sigma,optimization_alg=p$optimization_alg))
   sp=tc(NS$clogit_plus_glmm_cluster_sandwich_parts_cpp(as.matrix(Xd),as.numeric(yd),as.matrix(d$X_conc[s,,drop=F]),as.numeric(d$y_conc[s]),match(gc[s],unique(gc[s])),pr,isTRUE(d$has_discordant),isTRUE(d$has_concordant),max_abs_log_sigma=p$max_abs_log_sigma))
   c(if(!is.null(f)&&isTRUE(f$converged)&&abs(f$params[j])<=10)f$params[j] else NA, os(sp,j))}))}
 jk=as.numeric(suppressWarnings(p$approximate_jackknife_distribution_beta_hat_T_private("auto")))
 cbind(jk,NA_real_)}
jse=function(v){G=length(v); if(G<5||any(!is.finite(v)))NA else sqrt((G-1)/G*sum((v-mean(v))^2))}
one=function(k,seed,n,sd,bt,sparse=FALSE,verify=FALSE){
 G=gen(k,seed,n,sd,bt,sparse); inf=get(k)$new(G$d,model_formula=~.,verbose=FALSE); inf$num_cores=1L; p=inf$.__enclos_env__$private
 est=suppressWarnings(as.numeric(inf$compute_estimate()))[1]
 se0=suppressWarnings(tryCatch(as.numeric(p$get_standard_error())[1],error=function(e)NA)); cv=p$cached_values
 reason=if(is.null(cv$nonestimable_reason))"" else cv$nonestimable_reason[1]
 mod=if(!is.null(cv$s_beta_hat_T_model))cv$s_beta_hat_T_model else se0
 ci=function(s){r=suppressWarnings(tryCatch(as.numeric(inf$compute_ci(procedure=edi_wald(se=s)))[1:2],error=function(e)c(NA,NA)));r}
 au=ci("auto"); c1=ci("CR1"); Gn=max(G$g)
 out=c(seed=seed,est=est,own=se0,model=mod,auto_lo=au[1],auto_hi=au[2],cr1_lo=c1[1],cr1_hi=c1[2],os=NA,jk=NA,njkna=NA,osna=NA,maxdev=NA,G=Gn,pairs=sum(tabulate(G$g)==2),minlev=min(table(p$y)),sig=NA,vna=grepl("variance",reason),cr3=if(is.null(cv$cluster_cr3))NA else cv$cluster_cr3$se)
 if(is.finite(est)&&!REFIT&&grepl('CountKK',k)) return(out)
 if(is.finite(est)){ D=suppressWarnings(dels(k,inf,p)); out["jk"]=jse(D[,1])
  # The direct kernel refits lack the class's retries and its handling of a vanished ordinal level: ask the package.
  if(REFIT&&any(!is.finite(D[,1]))){D[,1]=NA; j=suppressWarnings(p$compute_jackknife_summary(unit="auto")); v=as.numeric(j$distribution); if(length(v)==nrow(D)) D[,1]=v; out["jk"]=j$std_error};out["os"]=jse(D[,2]);if(REFIT)out["njkna"]=sum(!is.finite(D[,1]));out["osna"]=sum(!is.finite(D[,2]));if(REFIT)out["maxdev"]=max(abs(D[,1]-est),na.rm=TRUE)
  ls=p$cached_mod$log_sigma; if(is.null(ls)) ls=p$cached_mod$log_sigma_u; if(!is.null(ls)) out["sig"]=exp(as.numeric(ls)[1])
  if(verify){r=suppressWarnings(p$compute_jackknife_summary(unit="auto"));cat(k,seed,"native jk",out["jk"],"pkg",r$std_error,"onestep",out["os"],"cr3",out["cr3"],"na",out["njkna"],sum(!is.finite(r$distribution)),"\n")}}
 out}
a=commandArgs(TRUE); t0=proc.time()[3]; reps=as.integer(a[3])
cls=strsplit(a[4],",")[[1]]; cells=strsplit(a[5],";")[[1]]; res=list(); nref=as.integer(a[6])
for(j in seq_len(reps)){ if((proc.time()[3]-t0)/60>as.numeric(a[2])){cat("budget stop at",j-1,"\n");break}
 REFIT=j<=nref
 for(k in cls) for(ci in seq_along(cells)){ z=as.numeric(strsplit(cells[ci],":")[[1]])
  bt=z[3]*c(continuous=.5,incidence=.8,proportion=.4,count=.35,ordinal=.8,survival=.4)[[rtype(k)]]; r=tryCatch(one(k,244000000L+j*10L+ci,z[1],z[2],bt,z[4]==1),error=function(e){cat(k,j,ci,conditionMessage(e),"\n");NULL})
  if(!is.null(r)) res[[length(res)+1]]=data.frame(k=k,n=z[1],sd=z[2],bt=bt,sparse=z[4],t(r)) }
 if(j%%10==0) saveRDS(do.call(rbind,res),a[1]) }
saveRDS(do.call(rbind,res),a[1]); cat("done",j,(proc.time()[3]-t0)/60,"\n")
