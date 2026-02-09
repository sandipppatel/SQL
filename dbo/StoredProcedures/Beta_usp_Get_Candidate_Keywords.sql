
CREATE PROCEDURE [Beta_usp_Get_Candidate_Keywords] 
/*

Author		 :	Sweta Rana
Created ON.	 :	14-4-2020
Description	 :	Get Candidate Keywords 
Parameter		 :	exec [Beta_usp_Candidate_GetKeywords_Details]

*/
@CandidateID int = NULL

AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON

		  SELECT CandidateSearchStringID,
				CandidateID,
				SearchString,
				CS.UserID,
				um.DisplayUserName,
				CreatedDate=CONVERT(VARCHAR(15),CS.CreatedDate,101)
		  FROM CandidateSearchString CS WITH(NOLOCK)
			INNER JOIN UserMaster UM WITH(NOLOCK)
				ON UM.UserID= CS.UserID
		  WHERE CandidateSearchStringID IN
		  (
			 SELECT MIN(CandidateSearchStringID)
			 FROM CandidateSearchString
			 WHERE CandidateID = @CandidateID
			 GROUP BY SearchString
		  )
		  ORDER BY CS.CreatedDate DESC;
 
    
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

