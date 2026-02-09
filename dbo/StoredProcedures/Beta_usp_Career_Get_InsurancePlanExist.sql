

CREATE PROCEDURE [Beta_usp_Career_Get_InsurancePlanExist]
/*
Author		:	Shailesh Desai
Created ON.	:	08-FEB-2021
Description :	Get Hire Candidate Insurance Plan
Parameter	:	exec [Beta_usp_Career_Get_InsurancePlanExist]				
*/
@CandidateID INT = 0,
@Year INT=0
AS

BEGIN
  BEGIN TRY    

		SELECT top 1  1 FROM CandidatePlanTxn CPT WITH(NOLOCK) 
		LEFT JOIN InsurancePlan IP WITH(NOLOCK) ON CPT.InsurancePlanID=IP.InsurancePlanID
		WHERE CandidateID = @CandidateID 
		AND IP.year=@Year
		--AND YEAR(CreatedDate) = YEAR(GETDATE())
			
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

