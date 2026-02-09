

CREATE PROCEDURE [dbo].[usp_IU_EmployeeEngage_EmailToCandidate]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 14-09-2016
-- Description	: Insert Employee_Engagement_EmailToCandidate generate EMAILTOCANDIDATE
-- 	Parameters	: Exec [usp_IU_EmployeeEngage_EmailToCandidate] 
						--@FromEmailID =92,
						--@EmailTo ='shaileshdesai@rangam.com',
						--@EmailSubject ='Test',
						--@EmailBody ='Test Email',
						--@CandidateIDs =952576,	
						--@UserID =1246,
						--@CCTo =NULL,
						--@BCCTo =NULL,
						--@EmailSentTypeID =1
						--@IsInstantMail =0
						
-- =============================================
-- Add the parameters for the stored procedure here		
       @FromEmailID INT
      ,@EmailTo VARCHAR(MAX)=NULL
      ,@EmailSubject VARCHAR(MAX)=NULL
      ,@EmailBody VARCHAR(MAX)=NULL      
	  ,@CandidateIDs VARCHAR(max) = NULL      
      ,@UserID INT
	  ,@CCTo VARCHAR(MAX)=NULL
	  ,@BCCTo VARCHAR(MAX)=NULL
	  ,@EmailSentTypeID INT
	  ,@IsInstantMail BIT=0
	  
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	DECLARE @ID INT =0
	DECLARE @EmailToCandidateTxnID INT =0
		
	---------------   Insert into Email To Candidate and Replica Table.
	SET @EmailBody= @EmailBody +'<input type="hidden" id="EmailToCandidateTxnID" value="#EmailToCandidateTxnID#" />'

	INSERT INTO [dbo].[EmailToCandidate]
          (   [FromEmailID]
			 ,[EmailTo]
			 ,[EmailSubject]
			 ,[EmailBody]
			 ,[EmailSentDate]
			 ,[EmailSentTypeID]			 
			 ,[UserID] 
          )  
    VALUES 
          (  @FromEmailID 
		    ,RTRIM(LTRIM(@EmailTo))
		    ,RTRIM(LTRIM(@EmailSubject))
		    ,RTRIM(LTRIM(@EmailBody))
		    ,GETDATE()
		    ,1 		     
		    ,@UserID
          ) 
	SET @ID =  IDENT_CURRENT('EmailToCandidate')

	----------------- Update email to candidate and replica Table.
	IF (@ID <> 0 or @ID IS NOT NULL)	
		BEGIN
			EXEC usp_IU_EmailToCandidateCCANDBCC @ID,@CCTo,@BCCTo

			DECLARE @tblCandidate 
					TABLE (  rowId INT
							,CandidateID INT
						  )		
			Declare @CandidateID INT

			INSERT INTO @tblCandidate
			SELECT * FROM DelimitedSplit8K(@CandidateIDs, ';') where Item<>0

			INSERT INTO EmailToCandidateTxn (EmailToCandidateID,CandidateID)
			SELECT @ID,CandidateID FROM @tblCandidate		
		END

	IF(@IsInstantMail=0)
		BEGIN
			EXEC usp_IU_Replica_EmailToCandidate @ID
		END
    
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

