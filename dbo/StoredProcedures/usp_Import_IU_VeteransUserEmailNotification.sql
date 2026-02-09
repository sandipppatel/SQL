CREATE PROCEDURE [dbo].[usp_Import_IU_VeteransUserEmailNotification]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 03-03-2017
-- Description	: Insert EmailNotification 
-- 	Parameters	: Exec [usp_Import_IU_VeteransUserEmailNotification] 
-- =============================================
-- Add the parameters for the stored procedure here		
       @EmailTo VARCHAR(1000)=NULL
      ,@EmailCc VARCHAR(2000)=NULL
	  ,@EmailBcc VARCHAR(2000)=NULL
	  ,@EmailSubject VARCHAR(500)=NULL
      ,@EmailBody VARCHAR(MAX)=NULL
	  ,@EmailSentDate DATETIME=null
      ,@VeteranID INT=0
	  ,@CaseWorkerID INT=0
	  ,@CaseWorkerEmail VARCHAR(255)=null
	  ,@VeteranUniqueID varchar(100)=NULL
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	
	DECLARE @CandidateID INT =0		
	DECLARE @EmailToCandidateID INT =0	
	IF @VeteranUniqueID IS NOT NULL OR @VeteranUniqueID<>''
		BEGIN
			
			SELECT @CandidateID=CandidateID FROM CandidatePortal WITH(NOLOCK) WHERE PortalResumeID=@VeteranUniqueID
			
			IF(@CandidateID IS NOT NULL AND @CandidateID<>0)
				BEGIN
					INSERT INTO [dbo].[EmailToCandidate]
						  ( 
							  [FromEmailID]
							 ,[EmailTo]
							 ,[EmailSubject]
							 ,[EmailBody]
							 ,[EmailSentDate]
							 ,[EmailSentTypeID]
							 ,[RequirementID]
							 ,[UserID] 
						  )  
					 VALUES 
						  (            
							 NULL 
							,RTRIM(LTRIM(@EmailTo))
							,RTRIM(LTRIM(@EmailSubject))
							,RTRIM(LTRIM(@EmailBody))
							,@EmailSentDate
							,NULL 
							,NULL
							,isnull((Select top 1 UserID from UserMaster Where UserEmail = @CaseWorkerEmail),55)
						  ) 
					Set  @EmailToCandidateID =  IDENT_CURRENT('EmailToCandidate') 
					
					IF (@EmailToCandidateID<>0 or @EmailToCandidateID IS NOT NULL)
						BEGIN		
							INSERT INTO [dbo].[EmailToCandidateTxn](EmailToCandidateID,CandidateID)  
								VALUES (@EmailToCandidateID,@CandidateID) 

							--INSERT EMAIL CC AND BCC
							EXEC usp_IU_EmailToCandidateCCANDBCC @EmailToCandidateID,@EmailCc,@EmailBcc
						END
				END 
		END
	SELECT  @CandidateID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

