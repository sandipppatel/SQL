CREATE PROCEDURE [Beta_usp_I_RchilliDetailsMaster] 
/*
Author		:	SWETA RANA
Created ON.	:	4-11-2020
Description :	IUpdate RchilliDeatils
Parameter	:	exec [Beta_usp_IU_Candidate_Flag]  @CandidateID = 0,
				@FlagIDs = NULL, 
				
*/
(
@CandidateID INT = 0,
@SelectionID INT=0,
@RchilliJsonData Varchar(MAX)='',
@UserID INT=0,
@ParsedFrom INT=0,  --1 Import Candidate 2 -Career 3-ProfileCreation 4 - SubmissionLevel
@CompanyID TINYINT= 0
)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON 
	IF NOT EXISTS (SELECT 1 FROM RchilliDetailsMaster WITH(NOLOCK) WHERE CandidateID=@CandidateID)
		BEGIN
			INSERT INTO [dbo].[RchilliDetailsMaster]
			   ([RchilliJsonData]
			   ,[CandidateID]
			   ,[SelectionID]
			   ,[CreatedDate]
			   ,[UserID]
			   ,[ParsedFrom]
			   ,[CompanyID])
			   VALUES (@RchilliJsonData,
			   @CandidateID,
			   @SelectionID,
			   GETDATE(),
			   @UserID,
			   @ParsedFrom,
			   @CompanyID
			   )
		END
	ELSE
		BEGIN
			DECLARE @Cnt INT=0
			SELECT @Cnt=ProfileUsedClick FROM [dbo].[RchilliDetailsMaster] WHERE CandidateID=@CandidateID
			UPDATE  [dbo].[RchilliDetailsMaster]  SET ProfileUsedClick= @Cnt+1 WHERE CandidateID=@CandidateID
		END
    SELECT 1 AS SUCCESS

	SET NOCOUNT OFF
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
	SELECT 0 AS SUCCESS
  END CATCH;
END

GO

