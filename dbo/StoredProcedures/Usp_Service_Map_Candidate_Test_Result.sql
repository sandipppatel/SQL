CREATE PROCEDURE [Usp_Service_Map_Candidate_Test_Result]
/*
Author		:	Haresh
Updated On  :	04/18/2018
Description :	Get All Test Result Email from kenexa and map with candidate result 
Parameters	:   Exec [Usp_Service_Map_Candidate_Test_Result] 
*/
AS
BEGIN
	BEGIN TRY
	
		SET NOCOUNT ON
		
		SELECT erc.EmailReceiveFromSvcCandidateID,ERM.EmailReceiveFromSvcID,ERC.CandidateID 
			,ERM.EmailFrom,erm.EmailSubject,erm.EmailBody,erm.BodyType
			FROM EmailReceiveFromSvcMaster ERM WITH(NOLOCK)
			INNER JOIN EmailReceiveFromSvcCandidate ERC WITH(NOLOCK)
				ON erc.EmailReceiveFromSvcID=erm.EmailReceiveFromSvcID
			WHERE ERC.IsTestResultEmail=0
			ORDER BY ERC.EmailReceiveFromSvcCandidateID DESC
			OFFSET 0 ROWS FETCH NEXT 10 ROWS ONLY
			OPTION (RECOMPILE);

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

