


CREATE PROCEDURE [Beta_Usp_App_Career_Get_InsurancePlanExist]
--==============================================================
--Author		:	Surbhi Yadav
--Created ON.	:	08-06-2021
--Description :	Get Hire Candidate Insurance Plan
--Parameter	:	exec [Beta_Usp_App_Career_Get_InsurancePlanExist]				
--==============================================================
@CandidateID INT = 0
,@Year INT=0
AS

BEGIN
  BEGIN TRY    

		SELECT top 1 1, CandidatePlanTxnID FROM CandidatePlanTxn CPT WITH(NOLOCK) 
		LEFT JOIN InsurancePlan IP WITH(NOLOCK) ON CPT.InsurancePlanID=IP.InsurancePlanID
		WHERE CandidateID = @CandidateID 
		AND CPT.year=@Year

  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

