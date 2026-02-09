
CREATE PROCEDURE[Usp_SC_SendContactUsEmail] 
-- =============================================
	-- Author		: Aravindhan
	-- Create date	: 2023-OCT-16
	-- Description	: Send email to rangam team when user contact TA landing page
	-- select * from emailtocandidate order by 1 desc

	-- Parameters	: exec Usp_SC_SendContactUsEmail 'fname','lname','f@lname.com','message','9952642491','companyName',NULL,12,3,'Support Provider'
	-- =============================================


@FirstName         VARCHAR(100)  = NULL,
@LastName         VARCHAR(100)  = NULL,
@EmailAddress     VARCHAR(255)  = NULL,
@Message          VARCHAR(1000) = NULL,
@PhoneNo          VARCHAR(15)   = NULL,
@OrganizationName VARCHAR(100)  = NULL,
@Address NVARCHAR(200)  = NULL,
@ContactUsReasonID  AS INT = NULL,
@CompanyUserTypeID AS INT = NULL,
@CompanyUserTypeText VARCHAR(100)  = NULL

  --select @SiteUrl =   -- Change to Staging url on release
							
AS
       BEGIN
	    BEGIN TRY	
	   					  
					       DECLARE @Reason VARCHAR(250) = NULL;
						  
						   DECLARE @EmailToCandidateID INT= 0;
						   DECLARE @EmailBodyReplace VARCHAR(MAX)=NULL
						   DECLARE @EmailBody VARCHAR(MAX)=NULL
						 
						    DECLARE @SiteUrl VARCHAR(200) = null;
							  select @SiteUrl = 'http://dev.talentarbor.com'
							 
		                   SELECT @EmailBody = Body from [TenantTemplateTxn] where Title='ContactUs' 	
						   
						   SELECT @Reason = ReasonText from ContactUsReason where ContactUsReasonID=@ContactUsReasonID	
															 
						   
						   

						   SET @EmailBodyReplace =@EmailBody

						     SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#FirstName#', ISNULL(@FirstName,''));
							 SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#LastName#', ISNULL(@LastName,''));
							 SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#Email#',ISNULL(@EmailAddress,''));
							 SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#Phone#',ISNULL(@PhoneNo,''));
							 SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#ClientName#',ISNULL(@OrganizationName,'N/A'));
							 SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#Location#',ISNULL(@Address,'N/A'));
							 SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#Reason#',ISNULL(@Reason,''));
							 SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#UserType#',ISNULL(@FirstName,''));
							 SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#Message#',ISNULL(@Message,''));
							 SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#created-date#',GetDate());

						
						 
								   
                            
							INSERT INTO dbo.EmailToCandidate
									 (FromEmailID,
									 EmailTo,
									 EmailSubject,
									 EmailBody,
									 EmailSentDate,
									 EmailSentTypeID,
									 UserTypeID,
									 CompanyID,
									 UserID)
								VALUES
									 (1, 
									  @EmailAddress,
									  'You’ve received a new message from TalentArbor',
									  @EmailBodyReplace,
									  GETDATE(),
									  9, 
									  1, 	
									  1,									
									  1);
					    
						 END TRY
						 BEGIN CATCH
							 EXEC uspErrorHandling;
						 END CATCH;
						 END

GO

