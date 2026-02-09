
CREATE PROCEDURE [Beta_Usp_IU_RchilliPastCandidateNotParsed]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 22-02-2021
	-- Description	: Insert Into RchilliProfileCreationNotParsedTxn when candidate is not parsed from Rchilli Profile Creation Service
	--Parameters	: Exec Beta_Usp_IU_RchilliPastCandidateNotParsed
	-- =============================================
	
	@CandidateID INT = 0 ,
	@ParsedFrom INT=0,
	@CompanyID TINYINT=1,
	@FileName varchar(250)=''
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @ID INT=0
		DECLARE @CandidateParsed INT=0
		IF NOT EXISTS (SELECT 1 FROM RchilliProfileCreationNotParsedTxn WITH(NOLOCK) WHERE CandidateID=@CandidateID)
			BEGIN
				INSERT INTO [dbo].[RchilliProfileCreationNotParsedTxn]
				  (
					[CandidateID]
				   ,[CreatedDate]
				   ,[ParsedFrom]
				   ,[ProfileClickUsed]
				   ,[CompanyID]
				   ,[FileName])
				 VALUES
				   (
				   @CandidateID
				   ,GETDATE()
				   ,@ParsedFrom
				   ,1
				   ,@CompanyID
				   ,@FileName
					)
			 SET @ID = IDENT_CURRENT('RchilliProfileCreationNotParsedTxn')

			 --Update AppConfig When Not Parsed  -- Added By Sweta 		
			
			--SET @CandidateParsed=(SELECT TOP 1 CAST(KeyValue AS INT) FROM AppConfig WITH(NOLOCK) WHERE KeyText='RchilliParse.PastCandiates.CandidateProcessed' AND CompanyID=@CompanyID	)
			
			--UPDATE AppConfig SET Keyvalue=@CandidateParsed+1
			-- WHERE KeyText='RchilliParse.PastCandiates.CandidateProcessed'AND CompanyID=@CompanyID
			END
		ELSE
			BEGIN
				UPDATE RchilliProfileCreationNotParsedTxn 
				SET ProfileClickUsed = ProfileClickUsed+1 
				WHERE CandidateID=@CandidateID

				SET @ID = @CandidateID

				--Update AppConfig When Candidate Is Totally Parsed  -- Added By Sweta 
						
				--SET @CandidateParsed=(SELECT TOP 1 CAST(KeyValue AS INT) FROM AppConfig WITH(NOLOCK) WHERE KeyText='RchilliParse.PastCandiates.CandidateProcessed' AND CompanyID=@CompanyID	)
				--UPDATE AppConfig SET Keyvalue=@CandidateParsed+1
				-- WHERE KeyText='RchilliParse.PastCandiates.CandidateProcessed'AND CompanyID=@CompanyID
			END
		SELECT @ID		

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

