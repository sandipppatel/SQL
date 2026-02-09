

CREATE PROCEDURE [Beta_Usp_App_Get_CandidateJobPreferences]
-- =============================================
	-- Author       : SURBHI YADAV
	-- Create date	: 2/10/2021
	-- Description	: Insert/update Job Preferences
	-- Parameters	: Exec [Beta_Usp_App_Get_CandidateJobPreferences] 1243162
-- ===============================================
@CandidateID int = 0

AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;

					SELECT DISTINCT JobSearchPriorityID
						,JobTypeIDs = Stuff( (Select  ',' + CAST(JobTypeID as varchar(20))
							 FROM CandidateJobtypeTxn CJT WITH (NOLOCK) 
						LEFT JOIN CandidateSalary CS WITH (NOLOCK) ON CJT.CandidateID = CS.CandidateID
						LEFT JOIN CandidateAvailability CA WITH (NOLOCK) ON CS.CandidateID = CA.CandidateID
						WHERE  CJT.CandidateID = @CandidateID 
						 ORDER BY  JobTypeID for XML path('')),1,1,'')
						,CJT.CandidateID 	
						,SalaryID
						,MinSalary
						,MaxSalary
						,IsNegotiable
						,CS.PayRateTypeID
						,PayRateTypeText
						,Relocation
						,AvailablityDate
						,AvailableWithIn
						,Comment 
						FROM CandidateMaster CM WITH (NOLOCK)
						INNER JOIN CandidateJobSearchPriority CJSP WITH (NOLOCK) ON CJSP.CandidateID = CM.CandidateID
					    INNER JOIN CandidateJobtypeTxn CJT WITH (NOLOCK) ON CJSP.CandidateID = CJT.CandidateID
						INNER JOIN CandidateSalary CS WITH (NOLOCK) ON CJT.CandidateID = CS.CandidateID
						INNER JOIN CandidateAvailability CA WITH (NOLOCK) ON CS.CandidateID = CA.CandidateID 
						INNER JOIN PayRateTypeMaster PR WITH (NOLOCK) ON CS.PayRateTypeID = PR.PayRateTypeID
						WHERE  CM.CandidateID = @CandidateID
	
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
		SELECT 0
	END CATCH;
END

GO

