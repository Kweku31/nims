# Run from this figures directory with Rscript plot.R
figure <- function(name,draw) {
  cairo_ps(paste0(name,".eps"),width=6.4,height=3.5,onefile=FALSE,family="sans")
  par(mar=c(4.2,7.5,.9,.8),las=1,mgp=c(3,.7,0),bty="l")
  draw(); dev.off()
  stopifnot(system2("ps2pdf",c("-dEPSCrop",paste0(name,".eps"),paste0(name,".pdf")))==0)
}
direct <- read.csv("direct.csv")
archives <- read.csv("archives.csv")
scope <- read.csv("scope.csv")
differences <- function(d,labels,groups,key,ls) {
  sc <- d[d$method=="scp",]; rs <- d[d$method=="rsync",]
  x <- merge(rs,sc,by=c(groups,key))
  x$delta <- x$delivery_wall_seconds.x-x$delivery_wall_seconds.y
  names(x)[names(x)==groups] <- "group"
  plot(range(c(0,x$delta))*1.1,c(.5,length(ls)+.8),type="n",yaxt="n",ylab="",xlab="Verified delivery: rsync minus SCP (s)")
  axis(2,seq_along(ls),labels, tick=FALSE)
  abline(v=0,lty=3)
  for(i in seq_along(ls)){
    vals <- x$delta[x$group==ls[i]]
    points(vals,i+seq(-.12,.12,length.out=length(vals)),pch=1,col="#135377")
    points(median(vals),i,pch=18,cex=1.3,col="#9B4716")
  }
  legend("topright",c("Block","Median"),pch=c(1,18),col=c("#135377","#9B4716"),bty="n",horiz=TRUE,cex=.8)
}
figure("direct_paired",function(){
  labs <- c("Parquet","gzip","Zstandard","Rewritten CSV","Source CSV")
  differences(direct,labs,"format","block",labs)
})
figure("archive_paired",function(){
  archives$method <- archives$transport
  archives$group <- paste(archives$artifact,archives$condition)
  differences(archives,c("AE-16, break","AE-16","gzip","Parquet"),"group","session",c("ae16 interrupted","ae16 clean","gzip clean","parquet clean"))
})
figure("delivery_scope",function(){
  labels <- ifelse(is.na(scope$k),scope$method,paste(ifelse(scope$method=="pca","PCA","AE"),scope$k))
  ix <- order(scope$fresh_data); par(mar=c(4.3,5,.9,.8))
  plot(range(scope[,c("existing_payload","fresh_data")]),c(.5,nrow(scope)+.75),log="x",type="n",ylab="",yaxt="n",xlab="Time through receiver recovery (s, log scale)")
  axis(2,seq_along(ix),labels[ix],tick=FALSE)
  segments(scope$existing_payload[ix],seq_along(ix),scope$fresh_data[ix],seq_along(ix),col="grey45")
  points(scope$existing_payload[ix],seq_along(ix),pch=1,col="#135377")
  points(scope$fresh_data[ix],seq_along(ix),pch=17,col="#9B4716")
  legend("bottomright",c("Existing payload","Fresh data"),col=c("#135377","#9B4716"),pch=c(1,17),bty="n",cex=.8)
})
