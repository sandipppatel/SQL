CREATE PROCEDURE [Beta_usp_IU_Candidate_Flag] 
/*
Author		:	HARESH KYADA.
Created ON.	:	02/19/2019
Description :	Candidate flag Details
Parameter	:	exec [Beta_usp_IU_Candidate_Flag]  @CandidateID = 0,
				@FlagIDs = NULL, 
				
*/
(
@CandidateID INT = 0,
@FlagID INT= 0,
@Comment VARCHAR(MAX) = NULL,
@CompanyID TINYINT=0)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON 
		IF(@CandidateID<>0 AND @FlagID<>0)
			BEGIN			  
				IF NOT EXISTS(SELECT 1 FROM CandidateFlag With(Nolock) WHERE FlagID = @FlagID
					  AND CandidateID= @CandidateID AND CompanyID=@CompanyID)
					BEGIN			  
						INSERT INTO CandidateFlag
						(
						  CandidateID,
						  FlagID,
						  Comment,
						  CompanyID
						)
						VALUES(@CandidateID,@FlagID,@Comment,@CompanyID)
					END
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

