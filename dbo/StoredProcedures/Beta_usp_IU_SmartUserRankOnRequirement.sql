CREATE PROCEDURE [Beta_usp_IU_SmartUserRankOnRequirement]
/*
	Author		:	Haresh
	Created ON.	:	25-10-2017
	Description :	Insert SmartUserRankOnRequirement
*/
@ATTACH RequirementAssignType READONLY
AS

BEGIN
  BEGIN TRY
	SET NOCOUNT ON
		--send email notification for assign 
		--Update assign user
		UPDATE SmartUserRankOnRequirement 
			SET SmartRank=AA.SmartRank	
			,Score=AA.Score
			,ModifiedDate=GETDATE()
		FROM @ATTACH AA
		WHERE SmartUserRankOnRequirement.RequirementID=AA.RequirementID 
			AND SmartUserRankOnRequirement.UserID=AA.UserID
			
		--insert assign user 
		INSERT INTO SmartUserRankOnRequirement(RequirementID
			,UserID
			,SmartRank
			,Score
			,ModifiedDate)
		SELECT AA.RequirementID
			,AA.UserID
			,AA.SmartRank
			,AA.Score
			,GETDATE()
			FROM @ATTACH AA
			LEFT JOIN SmartUserRankOnRequirement RST 
				ON rst.UserID=Aa.UserID 
					AND  RST.RequirementID=AA.RequirementID
			WHERE rst.UserID IS NULL 				
		--=================================		
		SELECT 1 AS ID 
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling	
  END CATCH;
END

GO

