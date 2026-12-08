# Run from this figures directory with Rscript plot.R
figure <- function(name, draw) {
  cairo_ps(paste0(name, ".eps"), width=6.3, height=3.4, onefile=FALSE, family="sans")
  par(mar=c(4,4.7,1,0.8), las=1, mgp=c(2.8,.7,0), bty="l")
  draw()
  dev.off()
  stopifnot(system2("ps2pdf", c("-dEPSCrop", paste0(name,".eps"), paste0(name,".pdf"))) == 0)
}
ret <- read.csv("retention.csv")
quality <- read.csv("fidelity.csv")
ink <- c("#135377","#9B4716")
figure("retained_fields_and_values", function() {
  ix <- match(c("FS_80_missingness","FS_80_clinical_review","FS_90_missingness","FS_90_clinical_review","FS_95_missingness","FS_95_clinical_review"),ret$selection)
  z <- ret[ix,]
  barplot(rbind(100*z$numeric/37,z$observed_pct), beside=TRUE, names.arg=c("80 M","80 P","90 M","90 P","95 M","95 P"), ylim=c(0,123),col=ink,border=NA,ylab="Retained (%)", xlab="Hourly missingness cutoff and selection rule", axes=FALSE)
  axis(2,at=seq(0,100,20)); legend("topleft",horiz=TRUE,bty="n",fill=ink,legend=c("Numeric fields","Observed cells"))
})
curves <- function(column, label, bounds) {
  for (j in 1:2) {
    z <- quality[quality$method==c("pca","autoencoder")[j],]
    if(j==1) plot(1:4,z[[column]],type="n",xaxt="n",xlab="Latent dimension",ylab=label,ylim=bounds)
    lines(1:4,z[[column]],type="b",pch=c(16,17)[j],lty=j,lwd=2,col=ink[j])
  }
  axis(1,1:4,c(2,4,8,16)); legend("topleft",c("PCA","Autoencoder"),col=ink,pch=c(16,17),lty=1:2,bty="n",cex=.85)
}
figure("reconstruction_and_neighbours",function() {
  par(mfrow=c(1,2),mar=c(4,3.8,1,.5),mgp=c(2.4,.6,0))
  curves("r2","Observed-value R-squared",c(0,1)); curves("nn5","Five-neighbour overlap",c(0,1))
})
figure("range_screen",function() curves("flag_pct","New range flags (%)",c(0,1.85)))
