
CREATE PROCEDURE [dbo].[usp_IU_EmailToCandidateCCANDBCC]
-- =============================================
-- Author		:	Nikita
-- Create date	:	24-09-2015
-- Description	:	Insert EmailToCandidateCC RETURN EmailToCandidateCCID AND EmailToCandidateBCCID
-- Parameters	:	Exec [usp_IU_EmailToCandidateCCANDBCC] 
-- =============================================
	-- Add the parameters for the stored procedure here		
	  @EmailToCandidateID INT
	  ,@CCTo VARCHAR(MAX)=NULL
	  ,@BCCTo VARCHAR(MAX)=NULL
AS
BEGIN
	BEGIN TRY
	DECLARE @EmailToCandidateCCID INT=0,
	@EmailToCandidateBCCID INT=0
	SET NOCOUNT ON;
	
	IF(@CCTo IS NOT NULL AND @CCTo<>'')
	BEGIN
		INSERT INTO [dbo].[EmailToCandidateCC]
          ( 
			 [EmailToCandidateID]
			,[CCTo]
          )  
     VALUES 
          (            
			 @EmailToCandidateID 
			,RTRIM(LTRIM(@CCTo))
          ) 
		--SET @EmailToCandidateCCID = IDENT_CURRENT('EmailToCandidateCC')
		
	
     END
	 IF(@BCCTo IS NOT NULL AND @BCCTo<>'')
	BEGIN
		INSERT INTO [dbo].[EmailToCandidateBCC]
          ( 
			 [EmailToCandidateID]
			,[BCCTo]
          )  
     VALUES 
          (            
			 @EmailToCandidateID 
			,RTRIM(LTRIM(@BCCTo))
          ) 
		--SET @EmailToCandidateBCCID = IDENT_CURRENT('EmailToCandidateBCC')
		
          
     END
	-- SELECT @EmailToCandidateBCCID,@EmailToCandidateCCID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

