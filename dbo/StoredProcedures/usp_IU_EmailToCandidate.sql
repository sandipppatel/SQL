CREATE PROCEDURE [dbo].[usp_IU_EmailToCandidate]
-- =============================================
-- Author		: Nikita
-- Create date	: 24-09-2015
-- Description	: Insert EmailToCandidate generate EMAILTOCANDIDATE
-- 	Parameters	: Exec [usp_IU_EmailToCandidate] 
-- =============================================
-- Change History 
--	No		Date		Author			Desc
--	1		17/05/2017	Haresh Kyada	Remove EmailToCandidateID from @EmailBody

-- Add the parameters for the stored procedure here		
       @FromEmailID INT
      ,@EmailTo VARCHAR(MAX)=NULL
      ,@EmailSubject VARCHAR(MAX)=NULL
      ,@EmailBody VARCHAR(MAX)=NULL
      ,@EmailSentTypeID INT
      ,@CandidateID INT=NULL
      ,@RequirementID INT
      ,@UserID INT
	  ,@CCTo VARCHAR(MAX)=NULL
	  ,@BCCTo VARCHAR(MAX)=NULL
	  ,@EmailReceiveFromSvcID INT=NULL
	  ,@EmailStatusID INT=NULL
	  ,@IsInstantMail BIT=0
	  ,@ATTACH EmailToCandidateAttachmentType READONLY
	  
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	DECLARE @ID INT =0
	DECLARE @EmailToCandidateTxnID INT =0

	IF @EmailSentTypeID=0
		BEGIN
			SET @EmailSentTypeID = NULL
		END
	---------------   Insert into Email To Candidate and Replica Table.
	-- set @EmailBody= @EmailBody +'<input type="hidden" id="EmailToCandidateID" value="#EmailToCandidateID#" />'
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
		     @FromEmailID 
		    ,RTRIM(LTRIM(@EmailTo))
		    ,RTRIM(LTRIM(@EmailSubject))
		    ,RTRIM(LTRIM(@EmailBody))
		    ,GETDATE()
		    ,@EmailSentTypeID 
		    ,@RequirementID 
		    ,@UserID
          ) 

	Set  @ID =  IDENT_CURRENT('EmailToCandidate') 
	
	
	
		
	----------------- Update email to candidate and replica Table.
	----set @EmailBody=@EmailBody + '<img src="http://www.sourcepros.com/Acknowledge/OpenMailCount?id='+rtrim(ltrim(str(@ID)))+'" alt="-" height="1" width="1" />'
	----update EmailToCandidate set  EmailBody= @EmailBody
	----	where EmailToCandidateID = @ID
		
		
	IF (@ID<>0 or @ID IS NOT NULL)
		BEGIN			

		--insert into replica table for send mail
			

			EXEC usp_IU_EmailToCandidateCCANDBCC @ID,@CCTo,@BCCTo
			
			EXEC usp_IU_EmailToCandidateAttachment @ATTACH,@EmailReceiveFromSvcID,@EmailStatusID,@ID

			--IF((@EmailReceiveFromSvcID<>0 AND @EmailReceiveFromSvcID IS NOT NULL )
			--	AND (@EmailStatusID<>0 AND @EmailStatusID IS NOT NULL))
			--	BEGIN
			--		EXEC usp_IU_EmailSendReceiveTxn @EmailReceiveFromSvcID,@ID,@EmailStatusID
			--	END

			---------------   Insert into Email To Candidate and Replica Table.
			IF (@CandidateID<>0 AND @CandidateID IS NOT NULL)
				BEGIN
					INSERT INTO [dbo].[EmailToCandidateTxn](EmailToCandidateID,CandidateID)  
					VALUES (@ID,@CandidateID) 
					SET @EmailToCandidateTxnID=IDENT_CURRENT('EmailToCandidateTxn')  

					IF((@EmailReceiveFromSvcID<>0 AND @EmailReceiveFromSvcID IS NOT NULL )
						AND (@EmailStatusID<>0 AND @EmailStatusID IS NOT NULL))
						BEGIN
							EXEC usp_IU_EmailSendReceiveTxn @EmailReceiveFromSvcID,@EmailToCandidateTxnID,@EmailStatusID
						END

				END
			--PRINT 'HELLO'
			IF(@IsInstantMail=0)
				BEGIN
					 EXEC usp_IU_Replica_EmailToCandidate @ID
				END


			

		END

	SELECT  @ID AS EmailToCandidateID,@EmailToCandidateTxnID AS EmailToCandidateTxnID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

