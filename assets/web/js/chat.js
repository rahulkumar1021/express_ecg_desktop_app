$(document).ready(function() {
	
	
	$('.toggle').click(function(e){
		var toggleState = $('.chat').css('display');
		
		$('.chat').slideToggle(400);
		
		if(toggleState == 'block') {
			$('div.toggle').fadeIn(400);
		}
		else {
			$('div.toggle').css('display','none');
		}
	});
	
	// scroll the chat to the bottom
	function scrollChatBottom() {
		//var scrollto = $('.chatArea')[0].scrollHeight;
		//$('.chatArea').scrollTop(scrollto);	
	}
	
});
