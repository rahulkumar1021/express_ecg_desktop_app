  var contextObjectlistFimalImage=[];

    var divideparam=25;
    var minusparam=4096;
    var addparam=-25;
 $(document).ready(function($) {
       contextObjectlistFimalImage=_initfinalimage();
DrawSTDImage();
   var hashes = window.location.href.slice(window.location.href.indexOf('?') + 1).split('&');
    for(var i = 0; i < hashes.length; i++)
    {
            //hash = hashes[i].split('=');
         ankitdata=hashes[i].split('=')[1];
    }
		AndroidDataFimalImage(ankitdata);
		hashes=null;
		ankitdata=null;

});

function AndroidDataFimalImage(data){
					var data =JSON.parse(data);
					for(var i=0;i<data.length;i++){
						var b=data[i];
						  var a=JSON.stringify(data[i]).replace("]","").replace("[","").replace("\"","").split(",");
						  var ecgObject=new ecgsleadData(a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7],a[8],a[9],a[10],a[11],a[1]);
                        drowCanvasFimalImage(ecgObject)
                        a=null;
                        ecgObject=null;
					}
					data=null;
					saveimage1()
				//setTimeout(saveimage1(), 2);

			   

}
function  drowCanvasFimalImage(_12LeadObject){

        if(_12LeadObject != null){
				for(var i=0;i<contextObjectlistFimalImage.length;i++){
                  var leadname= "L"+(i+1);
                  loopFimalImage(contextObjectlistFimalImage[i], ((minusparam- parseInt(_12LeadObject[leadname]))/divideparam)+addparam) ;
				}
        }
        _12LeadObject=null;
}
function DrawSTDImage() {

	var demo13 = document.getElementById("mycanvas133");
	 var ctx13= demo13.getContext('2d');



    ctx13.beginPath();

       ctx13.strokeStyle = '#000';
       ctx13.lineCap = "round";
      ctx13.lineJoin = "round";
         ctx13.lineWidth = 1;


    ctx13.moveTo(0.0, 57);
    ctx13.lineTo(5.0, 57.0);
	ctx13.lineTo(5, 20);
	ctx13.lineTo(15, 20);
	ctx13.lineTo(15, 57);
	ctx13.lineTo(20, 57);
    ctx13.stroke();


}
function loopFimalImage(drow,pyObject) {

      drow.px =drow.counter;
      drow.py= pyObject;


      drow.ctx.beginPath();
      drow.ctx.strokeStyle = '#000';
      drow.ctx.lineCap = "round";
      drow.ctx.lineJoin = "round";

      drow.ctx.lineWidth = 1;

      drow.ctx.moveTo(drow.opx,drow.opy);
      drow.ctx.lineTo(drow.px,drow.py);
      drow.ctx.stroke();
      drow.opx = drow.px;
      drow.opy = drow.py;
      if (drow.opx > drow.w) {
          //drow.px = 0
          //drow.opx = 0
          //drow.counter =0;
      }
      else{
      //For Micromax 0.60
          drow.counter = drow.counter+0.20
      }



      return drow;
}
getContextObjectfinalimage=function(context,width,height,px,py,opx,opy,speed,scanBarWidth,counter,name){
    
  

   

        $("#mycanvas110").css("background-image", "url('images/GG_5.png')");
        $("#mycanvas22").css("background-image", "url('images/GG_5.png')");
        $("#mycanvas33").css("background-image", "url('images/GG_5.png')");
        $("#mycanvas44").css("background-image", "url('images/GG_5.png')");
        $("#mycanvas55").css("background-image", "url('images/GG_5.png')");
        $("#mycanvas66").css("background-image", "url('images/GG_5.png')");

        $("#mycanvas77").css("background-image", "url('images/GG_5.png')");
        $("#mycanvas88").css("background-image", "url('images/GG_5.png')");
        $("#mycanvas99").css("background-image", "url('images/GG_5.png')");
        $("#mycanvas100").css("background-image", "url('images/GG_5.png')");
        $("#mycanvas111").css("background-image", "url('images/GG_5.png')");
        $("#mycanvas122").css("background-image", "url('images/GG_5.png')");
		$("#mycanvas133").css("background-image", "url('images/GG_5.png')");

      
    context.canvas.width= width;
    context.strokeStyle = '#000';
    context.lineWidth = 1;
    if(counter==20){
    	context.font = "14px Georgia";
    	context.fillText(name,5,18);
    	context.fillText("STD",1,78);
    	}else{
    	context.font = "14px Georgia";
    	context.fillText(name,5,18);
    	}
    this.ctx=context;
    this.w = width;
    this.h = height;
    this.px = px;
    this.py = py;
    this.opx = opx;
    this.opy = opy;
    this.speed = speed;
    this.scanBarWidth = scanBarWidth;
    this.counter=counter;

}

ecgsleadData=function(L1,L2,L3,L4,L5,L6,L7,L8,L9,L10,L11,L12,L13){
    this.L1=L1;
    this.L2=L2;
    this.L3=L3;
    this.L4=L4;
    this.L5=L5;
    this.L6=L6;
    this.L7=L7;
    this.L8=L8;
    this.L9=L9;
    this.L10=L10;
    this.L11=L11;
    this.L12=L12;
	this.L13=L13;
	

}
function _initfinalimage(){

    var contextObjectlistFimalImagelocal=[]
		var demo = document.getElementById("mycanvas110");
        var ctx = demo.getContext('2d');
        contextObjectlistFimalImagelocal.push(new getContextObjectfinalimage(ctx,demo.width,demo.height,0,demo.height * 0.8,0,demo.height * 0.8,3,5,0,"l"))
        var demo2 = document.getElementById("mycanvas22");
        var ctx2 = demo2.getContext('2d');
        contextObjectlistFimalImagelocal.push(new getContextObjectfinalimage(ctx2,demo2.width,demo2.height,0,demo2.height * 0.8,0,demo2.height * 0.8,3,5,0,"ll"))
        var demo3 = document.getElementById("mycanvas33");
        var ctx3= demo3.getContext('2d');
        contextObjectlistFimalImagelocal.push(new getContextObjectfinalimage(ctx3,demo3.width,demo3.height,0,demo3.height * 0.8,0,demo3.height * 0.8,3,5,0,"lll"))
        var demo4 = document.getElementById("mycanvas44");
        var ctx4= demo4.getContext('2d');
        contextObjectlistFimalImagelocal.push(new getContextObjectfinalimage(ctx4,demo4.width,demo4.height,0,demo4.height * 0.8,0,demo4.height * 0.8,3,5,0,"aVR"))
        var demo5 = document.getElementById("mycanvas55");
        var ctx5= demo5.getContext('2d');
        contextObjectlistFimalImagelocal.push(new getContextObjectfinalimage(ctx5,demo5.width,demo5.height,0,demo5.height * 0.8,0,demo5.height * 0.8,3,5,0,"aVL"))
        var demo6 = document.getElementById("mycanvas66");
        var ctx6= demo6.getContext('2d');
        contextObjectlistFimalImagelocal.push(new getContextObjectfinalimage(ctx6,demo6.width,demo6.height,0,demo6.height * 0.8,0,demo6.height * 0.8,3,5,0,"aVF"))
        var demo7 = document.getElementById("mycanvas77");
        var ctx7= demo7.getContext('2d');
        contextObjectlistFimalImagelocal.push(new getContextObjectfinalimage(ctx7,demo7.width,demo7.height,0,demo7.height * 0.8,0,demo7.height * 0.8,3,5,0,"V1"))
        var demo8 = document.getElementById("mycanvas88");
        var ctx8= demo8.getContext('2d');
        contextObjectlistFimalImagelocal.push(new getContextObjectfinalimage(ctx8,demo8.width,demo8.height,0,demo8.height * 0.8,0,demo8.height * 0.8,3,5,0,"V2"))
        var demo9 = document.getElementById("mycanvas99");
        var ctx9= demo9.getContext('2d');
        contextObjectlistFimalImagelocal.push(new getContextObjectfinalimage(ctx9,demo9.width,demo9.height,0,demo9.height * 0.8,0,demo9.height * 0.8,3,5,0,"V3"))
        var demo10 = document.getElementById("mycanvas100");
        var ctx10= demo10.getContext('2d');
        contextObjectlistFimalImagelocal.push(new getContextObjectfinalimage(ctx10,demo10.width,demo10.height,0,demo10.height * 0.8,0,demo10.height * 0.8,3,5,0,"V4"))
        var demo11 = document.getElementById("mycanvas111");
        var ctx11= demo11.getContext('2d');
        contextObjectlistFimalImagelocal.push(new getContextObjectfinalimage(ctx11,demo11.width,demo11.height,0,demo11.height * 0.8,0,demo11.height * 0.8,3,5,0,"V5"))
        var demo12 = document.getElementById("mycanvas122");
        var ctx12= demo12.getContext('2d');
        contextObjectlistFimalImagelocal.push(new getContextObjectfinalimage(ctx12,demo12.width,demo12.height,0,demo12.height * 0.8,0,demo12.height * 0.8,3,5,0,"V6"))

    	var demo13 = document.getElementById("mycanvas133");
    	 var ctx13= demo13.getContext('2d');
        contextObjectlistFimalImagelocal.push(new getContextObjectfinalimage(ctx13,$('#mycanvas133').width(),$('#mycanvas133').height(),20.0,57.0,20.0,57.0,3,5,20.0,"II"));
    return contextObjectlistFimalImagelocal;
}

