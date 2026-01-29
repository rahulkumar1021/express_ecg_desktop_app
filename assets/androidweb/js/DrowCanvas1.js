    var counter=0;
    var divideparam=12
    var minusparam=2047
    var dataarrayfromserver ="" ;
    var aftersplitarray=[];
    var _12Leadarray=[];
    var addparam=50;
    var holdingparam=50;
    counter=1;
    var wi=0;
    var samplecounter=1;
    var counteroftime = 0;    
    var timerObject=null;
    var flagfortimer=false;
    var start;
    var url="http://medicodb.in:9898/receiver";
    var socket=io.connect(url);         
    var contextObjectlist=[];
    var isnewUser=false;
    var curObject=null;
 $(document).ready(function($) {    
        contextObjectlist=_init();
        socket.emit("getdoctor","");      
        $( document ).on( 'change', '.selectdr', function() {
            if($(this).val()!=0){
                socket.emit("userbydr",$(".selectdr option:selected").text());   
            }        
        });            
        $( document ).on( 'click', '.connect', function() { 
                curObject=this;
                contextObjectlist=_init(); 
                socket.disconnect()              
                socket.connect();
                $('.chatclass').find('li').each(function( index ) {
                    var socketid=$(this).find('.socketid').attr('value');
                    $(this).find(".usershref").css("color","green");
                    if(socketid.length != 0 || socketid != ''){                                        
                        console.log("roomname"+$(".selectdr option:selected").text()+"act"+$(this).parent().find('.act').attr('value')+"socketid"+socketid)                    
                        socket.emit("leaveforview", {"roomname":$(".selectdr option:selected").text(),"act":$(this).parent().find('.act').attr('value'),"socketid":socketid})
                    }
                });           
                socket.emit("joinforview", {"roomname":$(".selectdr option:selected").text(),"act":$(this).parent().parent().find('.act').attr('value')})                
                  socket.on('socketid', function(msg){                                
                    $(curObject).parent().find('.socketid').attr('value',msg);
                    $(curObject).parent().find(".usershref").css("color","red");
                    $(".patientName").html($(curObject).parent().find(".usershref").html())
                    console.log($(curObject).parent().find(".usershref").html());
                    isnewUser=true;
                });                                        
        });      
        socket.on('data', function(msg){                           
               var c=msg.data.split(",");                 
               _12Leadarray.push(new ecgsleadData(c[0],c[1],c[2],c[3],c[4],c[5],c[6],c[7],c[8],c[9],c[10],c[11],true,counter));
               if(_12Leadarray.length>=50 && flagfortimer==false){
                    console.log("start.........................") 
                    timerObject=setInterval(populationGraph, 80);                               
                    flagfortimer=true; 
                    start = new Date;                     
               }     
        });
        socket.on('onlienUser', function(msg){  
            toastr.success(msg+' is Online');                                        
        });                      
        socket.on('drroom', function(msg){
            $(".selectdr").html("");
            $(".selectdr").append("<option value=''>Select Doctor</option>"); 
            var DrList=JSON.parse(msg)
            $.each( DrList,function(index, value) {
                index=index+1
                $(".selectdr").append("<option value='"+ index+"'>"+value+"</option>");                
            });               
        });
        socket.on('roombydr', function(msg){   
            var userObjectList=JSON.parse(msg);     
            $(".chatclass").html("");
             $.each( userObjectList,function(index, value) {                
                    $(".chatclass").append("<li><em><a  style='cursor:pointer; color:green' class='usershref connect' >"+value.patientName+"</a></em>&nbsp&nbsp"
                    +"<span style='display:none' class='act' value='"+value.act+"'/><span style='display:' class='socketid' value=''/></li></br>");                                     
            });               
        });
        socket.on('calculateObject', function(msg){ 
            console.log(msg) 
            var calObject=JSON.parse(msg)      
            $(".HR").html(calObject.msHeartRate)
            $(".TotalPVC").html(calObject.msTotalPVC)
            $(".RRInterval").html(calObject.msRRInterval)
            $(".TotalQRS").html(calObject.iTotal_QRS_Complexes);
        });       
        
});      
var temva=0 
function populationGraph(){                   
            if(flagfortimer == true && _12Leadarray.length == 0){
                    console.log("stop.........................")
                    clearInterval(timerObject);
                    flagfortimer=false;
            } 
            //console.log(_12Leadarray.length)                                                                                                                       
            if(_12Leadarray.length!=0){
                while(samplecounter!=50){
                   var _12LeadObject=_12Leadarray.shift();                                    
                   drowCanvas(_12LeadObject);                                    
                   samplecounter=samplecounter+1
                }                            
                samplecounter=1;                                                                           
            }else{
                console.log("data not found")
            }                
}
function  drowCanvas(_12LeadObject){
        if(_12LeadObject != null){
              //console.log(_12LeadObject + "count context+"+ contextObjectlist.length);                                    
              for(var i=0;i<contextObjectlist.length;i++){
                  var leadname= "L"+(i+1);
                  //console.log(((minusparam-parseInt(_12LeadObject[leadname]))/divideparam)+addparam)
                  loop(contextObjectlist[i], ((minusparam-parseInt(_12LeadObject[leadname]))/divideparam)+addparam) ;                                            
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
        drow.counter = drow.counter+0.20     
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
		// For Computer 
	//	w=wi/2.09;
		w=$(".div1").width();
	}
	else
	{
		$(".div1").css("width", "78%");
	   // w=wi;
	    w=$(".div1").width()+100;
		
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
		$(".labCanvas2").css("left", "15px");
		$(".labCanvas3").css("left", "15px");
		$(".labCanvas4").css("left", "15px");
		$(".labCanvas5").css("left", "15px");
		$(".labCanvas6").css("left", "15px");
		
		$(".labCanvas1").css("top", "370px");
		$(".labCanvas2").css("top", "475px");
		$(".labCanvas3").css("top", "580px");
		$(".labCanvas4").css("top", "685px");
		$(".labCanvas5").css("top", "790px");
		$(".labCanvas6").css("top", "895px");
		
			
		
		$(".labCanvas7").css("left", "15px");
		$(".labCanvas7").css("top", "1000px");	
		$(".labCanvas8").css("left", "15px");
		$(".labCanvas8").css("top", "1105px");
		$(".labCanvas9").css("left", "15px");
		$(".labCanvas9").css("top", "1210px");
		
		$(".labCanvas10").css("left", "15px");
		$(".labCanvas10").css("top", "1315px");
		$(".labCanvas11").css("left", "15px");
		$(".labCanvas11").css("top", "1420px");
		$(".labCanvas12").css("left", "15px");
		$(".labCanvas12").css("top", "1525px");
		$(".labCanvas12").css("top", "1525px");
		
	}

	
	//w=$(".div1").width();
	//$(".div1").width(w);
	//console.log(w);
	console.log(w);
	
    context.canvas.width=w;
    context.strokeStyle = '#ff0000';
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
		
		$(".labCanvas1").css("top", "880px");
		$(".labCanvas2").css("top", "985px");
		$(".labCanvas3").css("top", "1090px");
		$(".labCanvas4").css("top", "1195px");
		$(".labCanvas5").css("top", "1290px");		
		$(".labCanvas6").css("top", "1400px");
		
		$(".labCanvas7").css("left", "15px");
		$(".labCanvas7").css("top", "1485px");	
		
		$(".labCanvas8").css("left", "15px");
		$(".labCanvas8").css("top", "1590px");
		
		$(".labCanvas9").css("left", "15px");
		$(".labCanvas9").css("top", "1695px");
		
		$(".labCanvas10").css("left", "15px");
		$(".labCanvas10").css("top", "1800px");
		
		$(".labCanvas11").css("left", "15px");
		$(".labCanvas11").css("top", "1905px");
		
		$(".labCanvas12").css("left", "15px");
		$(".labCanvas12").css("top", "1990px");
		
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
		
		
		$(".labCanvas1").css("top", "80px");
		$(".labCanvas2").css("top", "185px");
		$(".labCanvas3").css("top", "290px");
		$(".labCanvas4").css("top", "395px");
		$(".labCanvas5").css("top", "500px");
		$(".labCanvas6").css("top", "605px");
		
		$(".labCanvas7").css("left", "15px");
		$(".labCanvas7").css("top", "705px");	
		
		$(".labCanvas8").css("left", "15px");
		$(".labCanvas8").css("top", "815px");
		
		$(".labCanvas9").css("left", "15px");
		$(".labCanvas9").css("top", "920px");
		
		$(".labCanvas10").css("left", "15px");
		$(".labCanvas10").css("top", "1025px");	
		
		$(".labCanvas11").css("left", "15px");
		$(".labCanvas11").css("top", "1130px");
		
		$(".labCanvas12").css("left", "15px"); 
		$(".labCanvas12").css("top", "1235px");
		
	}
	
}
