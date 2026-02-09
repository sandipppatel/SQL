
CREATE PROCEDURE[Usp_SC_supportProvider_AppliedCandidateDetails]
/*--------------------------------------------------------------
Author		: vishakha Thorave
Created On	: 18 JUL 2023
Description	: Candidate serch for requirement
Parameters	: exec Usp_SC_supportProvider_AppliedCandidateDetails '3,4'
---------------------------------------------------------------------*/
@CandidateIds varchar(100) = null
AS
BEGIN
	BEGIN TRY
	    SET NOCOUNT ON
		     SELECT 
			     C.FirstName,
		         C.FirstName+' '+C.LastName Name,
		         C.Email,
				 C.CandidateID
				 --CCM.IsRestrictedToOrganization			 	
			 FROM CandidateMaster C WITH(NOLOCK)
			 --left join CandidateCompanyMaster CCM on C.CandidateID =CCM.CandidateID
			 WHERE C.CandidateID 
			 IN (SELECT DATA FROM dbo.Udf_SC_Split(@CandidateIds, ','))
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

