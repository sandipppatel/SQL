
CREATE PROCEDURE [dbo].[Beta_usp_IU_EmailToCandidateReadFlagWithAcknowledge]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 03/13/2020
-- Description	: Read email flag updated when candidate read the email 
-- =============================================
@EmailToCandidateTxnID INT = 0
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from
			SET NOCOUNT ON;
            IF @EmailToCandidateTxnID <> 0
				BEGIN
					IF EXISTS(SELECT 1 FROM EmailToCandidateTxn WITH (NOLOCK)
                         WHERE EmailToCandidateTxnID = @EmailToCandidateTxnID
						  )
						BEGIN 
						   
							IF NOT EXISTS(SELECT 1 FROM SaveLog WITH (NOLOCK)
								WHERE SaveLogID = @EmailToCandidateTxnID)
								BEGIN
									
									IF NOT EXISTS(Select 1 from EmailToCandidateReadFlag WITH(NOLOCK) WHERE EmailToCandidateTxnID = @EmailToCandidateTxnID )
									   BEGIN
										   INSERT INTO EmailToCandidateReadFlag(EmailToCandidateTxnID,EmailReadDate)
										   VALUES(@EmailToCandidateTxnID,GETDATE());
									   END 
								    INSERT INTO SaveLog (SaveLogID)
								    Values(@EmailToCandidateTxnID)


									DECLARE @CID INT= 0;
									SET @CID =(SELECT TOP 1 CandidateID
									    FROM EmailToCandidateTxn ECT WITH (NOLOCK)
									    WHERE ECT.EmailToCandidateTxnID = @EmailToCandidateTxnID
									);                                    
                                    

									DECLARE @CandidateIsHired INT=0
									,@EmailTo VARCHAR(500)
									,@EmailBcc VARCHAR(500)
									,@EmailText NVARCHAR(MAX)
									,@UserName VARCHAR(50)
									,@SiteUrl VARCHAR(255)
									,@CompanyID INT=1
									,@CandidateName VARCHAR(100)
									,@LastName VARCHAR(50)
									,@Email VARCHAR(255)
									,@Home VARCHAR(20)
									,@Mobile VARCHAR(20)
									,@Address1 VARCHAR(250)
									,@ZIPCode VARCHAR(20)
									
									SELECT @CandidateName=CandidateName,@Email=Email,@Home=Home,@Mobile=Mobile,@Address1=MainAddress,@ZipCode=Zipcode
									FROM Beta_vw_Candidate_All_Detail WHERE candidateID=@CID

									SELECT @EmailText=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/HealthAwarenessForCoronavirusDisease.cshtml'
									AND CompanyID=@CompanyID

									SELECT @EmailTo=KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='HealthAwareness.Internal.EmailTo'
									AND CompanyID=@CompanyID

									SELECT @EmailBcc=KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='HealthAwareness.Internal.EmailBcc'
									AND CompanyID=@CompanyID

									SELECT @SiteUrl=KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='SiteURL'
									AND CompanyID=@CompanyID

									SET  @SiteURL=@SiteUrl+'/Candidate/Details/'+ltrim(rtrim(str(@CID)))
									
			

										SET @EmailText=REPLACE(@EmailText,'#CandidateName#',ISNULL(@CandidateName,''))
										SET @EmailText=REPLACE(@EmailText,'#Mobile#',ISNULL(isnull(stuff(stuff(isnull(@mobile,''), 4, 0, '-'), 8, 0, '-'),''),''))
										SET @EmailText=REPLACE(@EmailText,'#Home#',isnull(stuff(stuff(isnull(@Home,''), 4, 0, '-'), 8, 0, '-'),''))
										SET @EmailText=REPLACE(@EmailText,'#Address#',isnull(@Address1,'') + ' '+ isnull(@ZipCode,''))
										SET @EmailText=REPLACE(@EmailText,'#CandidateEmail#',ISNULL(@Email,''))
										SET @EmailText=REPLACE(@EmailText,'#Email#',ISNULL(@Email,''))
										SET @EmailText=REPLACE(@EmailText,'#ProfileUrl#',ISNULL(@SiteURL,'#'))
										SET @EmailText=REPLACE(@EmailText,'#DateTime#',Convert(varchar(20),(GETDATE())))
										
										DECLARE @EmailNotificationToUserID INT=0
										
										
										--EXEC Beta_usp_IU_EmailNotificationToUser 
										--	@EmailTo=@EmailTo,
										--	@EmailBCC =@EmailBcc,
										--	@EmailCC =NULL,
										--	@EmailSubject ='Prevention & Treatment for Coronavirus disease 2019 (COVID-19) Acknowledge',
										--	@EmailBody =@EmailText,
										--	@FromEmailID =1,
										--	@SenderUserID=55,--default auto generated user due to not allowed NULL
										--	@CompanyID=@CompanyID,
										--	@ID = @EmailNotificationToUserID OUTPUT
										INSERT INTO [dbo].[EmailNotificationToUser]
												   (EmailTo,
												   EmailBCC,
												   EmailSubject,
												   EmailBody,
												   SentDate,
												   FromEmailID,
												   SenderUserID,
												   IsMailSent
												   ,CompanyID
												   )  
											    VALUES 
												   (            
												   @EmailTo,		
												   @EmailBCC,
												   'Prevention & Treatment for Coronavirus disease 2019 (COVID-19) Acknowledge',
												   @EmailText,
												   GETDATE(),
												   1,
												   55,
												   0,
												   1
												   ) 
                                END;
						   
								
							 
                        END;
                END;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

