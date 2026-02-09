

CREATE PROCEDURE [dbo].[Usp_SC_IU_EmailToCandidateCCANDBCC]
-- =============================================
-- Author		:	Haresh Kyada
-- Replica		:	Usp_SC_IU_EmailToCandidateCCANDBCC
-- Create date	:	06/22/2022
-- Description	:	Insert EmailToCandidateCC RETURN EmailToCandidateCCID AND EmailToCandidateBCCID
-- =============================================
-- Add the parameters for the stored procedure here		
@EmailToCandidateID INT
,@CCTo VARCHAR(MAX)=NULL
,@BCCTo VARCHAR(MAX)=NULL
AS
BEGIN
	BEGIN TRY
		DECLARE @EmailToCandidateCCID INT=0,@EmailToCandidateBCCID INT=0
		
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
				
			END	
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

