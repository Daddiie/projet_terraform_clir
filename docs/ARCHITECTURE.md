							[ Internet ] 
							     │ 
							     ▼ 
 Application Load Balancer (ALB) ] (Subnets Publics Multi-AZ : us-east-1a &amp; us-east-1b) 
							     │ 
							     ▼ 
				[ Target Group (HTTP / Health Check sur /) ] 
							     │ 
	       ┌─────────────────────┴─────────────────────┐ 
           ▼ 							               ▼ 
[ Subnet Public 10.0.1.0/24                  [ Subnet Public 10.0.2.0/24 ]
     Zone us-east-1a)		                       (Zone us-east-1b) 
	      │ 							                    │ 
		  ▼ 							                    ▼ 
[ Auto Scaling Group ] 				        	  [ Auto Scaling Group ] 
   Instance EC2 Web 1 				        	    Instance EC2 Web 2 
(SG Web : HTTP depuis ALB) 			     		(SG Web : HTTP depuis ALB)
