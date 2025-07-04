    var counter=0;
    var divideparam=12
    var minusparam=2047
    var addparam=50;
    var dataarrayfromserver ="" ;
    var aftersplitarray=[];
    var _12Leadarray=[];
    var addparam=50;
    var holdingparam=50;
    counter=1;
    var wi=0;
    var samplecounter=1;
    var slidercounter=0;
    var counteroftime = 0;
    var timerObject=null;
    var flagfortimer=false;
    var start;
    var url="http://localhost:9898/receiver";


    var contextObjectlist=[];
    var isnewUser=false;
    var curObject=null;
    var reportStatus=0;
 $(document).ready(function($) {
        var drnumber=getParameterByName('docid');
        var encServiceID=getParameterByName('encServiceID');
        reportStatus=getParameterByName('reportStatus');
        var testStartTime = getParameterByName('testStartTime');
        var testEndTime = getParameterByName('testEndTime');
        //$("#modelOpen").attr('data-toggle', 'modal');
        //$("#modelOpen").attr('data-target', "#cloneModal");



        contextObjectlist=_init();


        $( document ).on( 'change', '.selectdr', function() {
            if($(this).val()!=0){

            }
        });
        $( document ).on( 'click', '.playbtn', function() {

           // console.log(splitdata(startdate));
          //  console.log(splitdata(enddate));

        });
        $('#cloneModal').on('shown.bs.modal', function () {

        });
        $( document ).on( 'click', '.connect', function() {
                curObject=this;
                contextObjectlist=_init();



        });







       // alert(startdate + enddate)

});
function savePageFimalImage(b){
Android.stopdevies();
 window.location="finalimage1.html?b="+b;
 b=null;
}

 function dateFormateELR(strDate){
    var str = ''+strDate;
    return new Date(str.substr(4,4),str.substr(2,2),str.substr(0,2),str.substr(8,2),str.substr(10,2),str.substr(12,2));
}
function splitdata(strDate){
    var datstring="";
    var datearray=strDate.split('/')
    datstring=datstring+(datearray[0].length==1? "0"+datearray[0]:datearray[0])
    datstring=datstring+(datearray[1].length==1? "0"+datearray[1]:datearray[1])
    var yeararray=datearray[2].split(" ")
    datstring=datstring+yeararray[0];
    var hrarray=yeararray[1].split(":");
    datstring=datstring+(hrarray[0].length==1? "0"+hrarray[0]:hrarray[0]);
    datstring=datstring+(hrarray[1].length==1? "0"+hrarray[1]:hrarray[1]);
    datstring=datstring+(hrarray[2].length==1? "0"+hrarray[2]:hrarray[2]);
    return datstring
}

function getParameterByName(name, url) {
    if (!url) url = window.location.href;
    name = name.replace(/[\[\]]/g, "\\$&");
    var regex = new RegExp("[?&]" + name + "(=([^&#]*)|&|#|$)"),
        results = regex.exec(url);
    if (!results) return null;
    if (!results[2]) return '';
    return decodeURIComponent(results[2].replace(/\+/g, " "));
}
var temva=0
function populationGraph(){

            if(flagfortimer == true && _12Leadarray.length == 0){
                   // console.log("stop.........................")
                    //clearInterval(timerObject);
                    //clearInterval(populationGraph)
                   // flagfortimer=false;
            }
            //console.log(_12Leadarray.length)
            if(_12Leadarray.length!=0){
               // console.log("sample rate"+_12Leadarray.length)
                while(samplecounter<=45){
                   var _12LeadObject=_12Leadarray.shift();
                   drowCanvas(_12LeadObject);
                   samplecounter=samplecounter+1
                   slidercounter++
                }
                samplecounter=1;
            }else{
               // console.log("data not found")
            }
}

function savePageFimalImage_EDS_Device(b){
//console.log("bb:"+b)
var temp=b.replace(/"/g, '');
//console.log("temp"+temp)
 window.location="finalimage1.html?b="+temp;
 b=null;
}

function AndroidData(msg){
					var data =JSON.parse(msg);
					for(var i=0;i<data.length;i++){
						var b=data[i];
						//console.log(b)
						  var a=JSON.stringify(data[i]).replace("]","").replace("[","").replace("\"","").split(",");
						 var ecgObject=new ecgsleadData(a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7],a[8],a[9],a[10],a[11],0,0);
				//		  console.log( JSON.stringify(ecgObject))
                        _12Leadarray.push(ecgObject)
					}
					if(_12Leadarray.length>=10 && flagfortimer==false){
               //     console.log("start.........................")
                    timerObject=setInterval(populationGraph, 0);
                    flagfortimer=true;
                    start = new Date();
               }

}
function  drowCanvas(_12LeadObject){
    //console.log(_12LeadObject.length)
        if(_12LeadObject != null){
              //console.log(_12LeadObject + "count context+"+ contextObjectlist.length);
              for(var i=0;i<contextObjectlist.length;i++){
                  var leadname= "L"+(i+1);
                  //console.log(((minusparam-parseInt(_12LeadObject[leadname]))/divideparam)+addparam)
                  //loop(contextObjectlist[i], ((minusparam-parseInt(_12LeadObject[leadname]))/divideparam)+addparam) ;
                 loop(contextObjectlist[i], parseInt(_12LeadObject[leadname])) ;
                  //loop(contextObjectlist[i], (((minusparam-parseInt(_12LeadObject[leadname]))/divideparam)+addparam)) ;
              }
        }
}

function loop(drow,pyObject) {
    if(isnewUser == true){
       drow.px = 0
        drow.opx = 0
        drow.counter =0;
        isnewUser=false
    }else{
    drow.px =drow.counter;
    drow.py= pyObject;
    drow.ctx.clearRect(drow.px,0, drow.scanBarWidth, drow.h);
    drow.ctx.beginPath();
    drow.ctx.moveTo(drow.opx, drow.opy);
    drow.ctx.lineTo(drow.px, drow.py);
    drow.ctx.stroke();
    drow.opx = drow.px;
    drow.opy = drow.py;
    if (drow.opx > drow.w) {
        drow.px = 0
        drow.opx = 0
        drow.counter =0;
    }
    else{
    //For Micromax 0.60
        drow.counter = drow.counter+0.70

    }
    drow.currentsample++;
    }

    return drow;
}
getContextObject=function(context,width,height,px,py,opx,opy,speed,scanBarWidth,counter,currentsample){
    wi=$(window).width()-25;
    w=$(".div1").width();

    if ((screen.width>=1024) && (screen.height>=768))
    {
      /*  // For Computer
    //  w=wi/2.09;
*/        w=$(".div1").width();
    }
    else
    {

        $(".div1").css("width", "78%");
       // w=wi;
        w=$(".div1").width()+200;

        $("#mycanvas1").css("background-image", "url('875.png')");
        $("#mycanvas2").css("background-image", "url('875.png')");
        $("#mycanvas3").css("background-image", "url('875.png')");
        $("#mycanvas4").css("background-image", "url('875.png')");
        $("#mycanvas5").css("background-image", "url('875.png')");
        $("#mycanvas6").css("background-image", "url('875.png')");

        $("#mycanvas7").css("background-image", "url('875.png')");
        $("#mycanvas8").css("background-image", "url('875.png')");
        $("#mycanvas9").css("background-image", "url('875.png')");
        $("#mycanvas10").css("background-image", "url('875.png')");
        $("#mycanvas11").css("background-image", "url('875.png')");
        $("#mycanvas12").css("background-image", "url('875.png')");

        $(".div1").css("margin-left", "6%");
        $(".div2").css("margin-left", "6%");


              $(".labCanvas1").css("left", "15px");
              $(".labCanvas1").css("top", "35px");

<<<<<<< HEAD
              $(".labCanvas2").css("left", "15px");
              $(".labCanvas2").css("top", "140px");  // minus 280

              $(".labCanvas3").css("left", "15px");
              $(".labCanvas3").css("top", "245px");

              $(".labCanvas4").css("left", "15px");
              $(".labCanvas4").css("top", "350px");

              $(".labCanvas5").css("left", "15px");
              $(".labCanvas5").css("top", "455px");

              $(".labCanvas6").css("left", "15px");
              $(".labCanvas6").css("top", "560px");

              $(".labCanvas7").css("left", "15px");
              $(".labCanvas7").css("top", "665px");

              $(".labCanvas8").css("left", "15px");
              $(".labCanvas8").css("top", "770px");

              $(".labCanvas9").css("left", "15px");
              $(".labCanvas9").css("top", "880px");

              $(".labCanvas10").css("left", "15px");
              $(".labCanvas10").css("top", "985px");

              $(".labCanvas11").css("left", "15px");
              $(".labCanvas11").css("top", "1090px");

              $(".labCanvas12").css("left", "15px");
              $(".labCanvas12").css("top", "1195px");
=======
                 $(".labCanvas2").css("left", "15px");
                                   $(".labCanvas2").css("top", "150px");  // minus 280

                                   $(".labCanvas3").css("left", "15px");
                                   $(".labCanvas3").css("top", "265px");

                                   $(".labCanvas4").css("left", "15px");
                                   $(".labCanvas4").css("top", "380px");

                                   $(".labCanvas5").css("left", "15px");
                                   $(".labCanvas5").css("top", "495px");

                                   $(".labCanvas6").css("left", "15px");
                                   $(".labCanvas6").css("top", "610px");

                                   $(".labCanvas7").css("left", "15px");
                                   $(".labCanvas7").css("top", "720px");

                                   $(".labCanvas8").css("left", "15px");
                                   $(".labCanvas8").css("top", "840px");

                                   $(".labCanvas9").css("left", "15px");
                                   $(".labCanvas9").css("top", "960px");

                                   $(".labCanvas10").css("left", "15px");
                                   $(".labCanvas10").css("top", "1080px");

                                   $(".labCanvas11").css("left", "15px");
                                   $(".labCanvas11").css("top", "1190px");

                                   $(".labCanvas12").css("left", "15px");
                                   $(".labCanvas12").css("top", "1295px");
>>>>>>> origin/External_usb_camera

    }




    context.canvas.width=w;
    context.strokeStyle = '#1B92D0';
    context.lineWidth = 2;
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
    this.currentsample=currentsample;
}
function populatefromfile(arrayCounter){
    loop(contextObject,((minusparam-parseInt(aftersplitarray[arrayCounter].trim()))/16)+50)
}
ecgsleadData=function(L1,L2,L3,L4,L5,L6,L7,L8,L9,L10,L11,L12,isSecondCompleted,counter){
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
    this.isSecondCompleted=isSecondCompleted
    this.counter=counter
}
function _init(){
    var contextObjectlistlocal=[]
	var demo = document.getElementById("mycanvas1");
    var ctx = demo.getContext('2d');
    contextObjectlistlocal.push(new getContextObject(ctx,demo.width,demo.height,0,demo.height * 0.8,0,demo.height * 0.8,3,5,0,1))
    var demo2 = document.getElementById("mycanvas2");
    var ctx2 = demo2.getContext('2d');
    contextObjectlistlocal.push(new getContextObject(ctx2,demo2.width,demo2.height,0,demo2.height * 0.8,0,demo2.height * 0.8,3,5,0,1))
    var demo3 = document.getElementById("mycanvas3");
    var ctx3= demo3.getContext('2d');
    contextObjectlistlocal.push(new getContextObject(ctx3,demo3.width,demo3.height,0,demo3.height * 0.8,0,demo3.height * 0.8,3,5,0,1))
    var demo4 = document.getElementById("mycanvas4");
    var ctx4= demo4.getContext('2d');
    contextObjectlistlocal.push(new getContextObject(ctx4,demo4.width,demo4.height,0,demo4.height * 0.8,0,demo4.height * 0.8,3,5,0,1))
    var demo5 = document.getElementById("mycanvas5");
    var ctx5= demo5.getContext('2d');
    contextObjectlistlocal.push(new getContextObject(ctx5,demo5.width,demo5.height,0,demo5.height * 0.8,0,demo5.height * 0.8,3,5,0,1))
    var demo6 = document.getElementById("mycanvas6");
    var ctx6= demo6.getContext('2d');
    contextObjectlistlocal.push(new getContextObject(ctx6,demo6.width,demo6.height,0,demo6.height * 0.8,0,demo6.height * 0.8,3,5,0,1))
    var demo7 = document.getElementById("mycanvas7");
    var ctx7= demo7.getContext('2d');
    contextObjectlistlocal.push(new getContextObject(ctx7,demo7.width,demo7.height,0,demo7.height * 0.8,0,demo7.height * 0.8,3,5,0,1))
    var demo8 = document.getElementById("mycanvas8");
    var ctx8= demo8.getContext('2d');
    contextObjectlistlocal.push(new getContextObject(ctx8,demo8.width,demo8.height,0,demo8.height * 0.8,0,demo8.height * 0.8,3,5,0,1))
    var demo9 = document.getElementById("mycanvas9");
    var ctx9= demo9.getContext('2d');
    contextObjectlistlocal.push(new getContextObject(ctx9,demo9.width,demo9.height,0,demo9.height * 0.8,0,demo9.height * 0.8,3,5,0,1))
    var demo10 = document.getElementById("mycanvas10");
    var ctx10= demo10.getContext('2d');
    contextObjectlistlocal.push(new getContextObject(ctx10,demo10.width,demo10.height,0,demo10.height * 0.8,0,demo10.height * 0.8,3,5,0,1))
    var demo11 = document.getElementById("mycanvas11");
    var ctx11= demo11.getContext('2d');
    contextObjectlistlocal.push(new getContextObject(ctx11,demo11.width,demo11.height,0,demo11.height * 0.8,0,demo11.height * 0.8,3,5,0,1))
    var demo12 = document.getElementById("mycanvas12");
    var ctx12= demo12.getContext('2d');
    contextObjectlistlocal.push(new getContextObject(ctx12,demo12.width,demo12.height,0,demo12.height * 0.8,0,demo12.height * 0.8,3,5,0,1))
    return contextObjectlistlocal;
}
function show(){
    $("#btnShowPatientInfo").css("display", "none");
    $("#btnHidePatientInfo").css("display", "block");

    $("#patientInfomationDiv").css("display", "block");


    if ((screen.width>=1024) && (screen.height>=768))
    {
        $(".labCanvas1").css("top", "260px");
        $(".labCanvas7").css("top", "260px");

        $(".labCanvas2").css("top", "360px");
        $(".labCanvas8").css("top", "360px");

        $(".labCanvas3").css("top", "465px");
        $(".labCanvas9").css("top", "465px");

        $(".labCanvas4").css("top", "575px");
        $(".labCanvas10").css("top", "575px");

        $(".labCanvas5").css("top", "680px");
        $(".labCanvas11").css("top", "680px");

        $(".labCanvas6").css("top", "780px");
        $(".labCanvas12").css("top", "780px");
    }
    else
    {

         $(".labCanvas1").css("left", "15px");
         $(".labCanvas1").css("top", "315px");

         $(".labCanvas2").css("left", "15px");
         $(".labCanvas2").css("top", "420px");

         $(".labCanvas3").css("left", "15px");
         $(".labCanvas3").css("top", "525px");

         $(".labCanvas4").css("left", "15px");
         $(".labCanvas4").css("top", "630px");

         $(".labCanvas5").css("left", "15px");
         $(".labCanvas5").css("top", "735px");

         $(".labCanvas6").css("left", "15px");
         $(".labCanvas6").css("top", "840px");

         $(".labCanvas7").css("left", "15px");
         $(".labCanvas7").css("top", "945px");

         $(".labCanvas8").css("left", "15px");
         $(".labCanvas8").css("top", "1050px");

         $(".labCanvas9").css("left", "15px");
         $(".labCanvas9").css("top", "1160px");

         $(".labCanvas10").css("left", "15px");
         $(".labCanvas10").css("top", "1265px");

         $(".labCanvas11").css("left", "15px");
         $(".labCanvas11").css("top", "1365px");

         $(".labCanvas12").css("left", "15px");
         $(".labCanvas12").css("top", "1470px");

    }



}
function hide(){
    $("#btnShowPatientInfo").css("display", "block");
    $("#btnHidePatientInfo").css("display", "none");
    $("#patientInfomationDiv").css("display", "none");


    if ((screen.width>=1024) && (screen.height>=768))
    {

        $(".labCanvas1").css("top", "135px");
        $(".labCanvas7").css("top", "135px");

        $(".labCanvas2").css("top", "240px");
        $(".labCanvas8").css("top", "240px");

        $(".labCanvas3").css("top", "345px");
        $(".labCanvas9").css("top", "345px");

        $(".labCanvas4").css("top", "450px");
        $(".labCanvas10").css("top", "450px");

        $(".labCanvas5").css("top", "555px");
        $(".labCanvas11").css("top", "555px");

        $(".labCanvas6").css("top", "660px");
        $(".labCanvas12").css("top", "660px");
    }
    else
    {


        $(".labCanvas1").css("top", "150px");
        $(".labCanvas2").css("top", "255px");
        $(".labCanvas3").css("top", "360px");
        $(".labCanvas4").css("top", "465px");
        $(".labCanvas5").css("top", "580px");
        $(".labCanvas6").css("top", "685px");

        $(".labCanvas7").css("left", "15px");
        $(".labCanvas7").css("top", "785px");

        $(".labCanvas8").css("left", "15px");
        $(".labCanvas8").css("top", "895px");

        $(".labCanvas9").css("left", "15px");
        $(".labCanvas9").css("top", "1000px");

        $(".labCanvas10").css("left", "15px");
        $(".labCanvas10").css("top", "1105px");

        $(".labCanvas11").css("left", "15px");
        $(".labCanvas11").css("top", "1210px");

        $(".labCanvas12").css("left", "15px");
        $(".labCanvas12").css("top", "1315px");

    }

}
