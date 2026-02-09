
CREATE PROCEDURE [Usp_SC_JobSeeker_Get_Preferences]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 15 SEPT 2022
-- Description	: Get  Preference
-- EXEC Usp_SC_JobSeeker_Get_Preferences 14177
-- =============================================
--Update History
-------------------------------------------------------------------------------
--Sr.No      Updated date			 Updated By			Description 
-- 1.        05 Dec 2023			 Toseef				Added @ZIPCodeFormatted param
@CandidateID INT = 0
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		
		SELECT CM.CandidateID
			,CM.Relocation		
			,CJP.JobSearchPriorityID
			,CT.TravelID
			,CT.IsRelyOnPublicTransportation

			,CS.MinSalary
			,CS.IsNegotiable
			,CS.PayRateTypeID
			,Cs.CurrencyID
		FROM CandidateMaster CM WITH(NOLOCK)		
		LEFT JOIN CandidateJobSearchPriority CJP WITH(NOLOCK)
			ON CJP.CandidateID=CM.CandidateID
		LEFT JOIN CandidateTravel CT WITH(NOLOCK)
			ON CT.CandidateID=CM.CandidateID
		LEFT JOIN CandidateSalary CS WITH(NOLOCK)
			ON CS.CandidateID=CM.CandidateID
		WHERE CM.CandidateID=@CandidateID
		
		--job types		
		SELECT CandidateJobtypeTxnID
			,CandidateID
			,JobTypeID 
		FROM CandidateJobtypeTxn WITH(NOLOCK) WHERE CandidateID=@CandidateID	
		
		--category
		SELECT CandidateCategoryTxnId
			,CandidateCategoryMasterID
			,CandidateID 
		FROM CandidateCategoryTxn WITH(NOLOCK) WHERE CandidateID=@CandidateID	

		--work type i.e. remote,office
		SELECT CandidateWorkTypeTxnID
			,CandidateID
			,RemoteOptionTypeID
		FROM CandidateWorkTypeTxn WITH(NOLOCK) WHERE CandidateID=@CandidateID
		
		--desired job title
		SELECT CandidateDesiredJobTitleTxnID
			,CandidateID
			,CJT.JobTitleID
			,JobTitleText
		FROM CandidateDesiredJobTitleTxn CJT WITH(NOLOCK) 
		INNER JOIN JobTitleMaster JTM WITH(NOLOCK)
			ON JTM.JobTitleID=CJT.JobTitleID
		WHERE CandidateID=@CandidateID
		
		SELECT CR.RelocationID
			,CR.StateID
			,CR.CityID
			,CR.CandidateID
			,CR.CompanyID
			,CR.ZIPCodeID
			,CR.CountryID
			,ZM.ZIPCode
			,ZIPCode=CMZ.CityName+','+SMZ.StateShortName+','+ZM.ZIPCode
			,ZIPCodeFormatted=CMZ.CityName+', '+SMZ.StateShortName+' '+ZM.ZIPCode
			,CityName=CITYM.CityName+','+SMC.StateShortName
			,StateName=SM.StateName+','+SM.StateShortName
			,SM.StateShortName
			,CM.CountryName
			,CM.CountryShortName
		FROM CandidateRelocation CR WITH(NOLOCK) 
		 LEFT JOIN ZIPCodeMaster ZM WITH(NOLOCK) 
			ON ZM.ZIPCodeID = CR.ZIPCodeID 
		 LEFT JOIN CityMaster CMZ WITH(NOLOCK) 
			ON CMZ.CityID=ZM.CityID
		LEFT JOIN StateMaster SMZ WITH(NOLOCK) 
			ON SMZ.StateID=CMZ.StateID

		 LEFT JOIN CityMaster CITYM WITH(NOLOCK) 
			ON CITYM.CityID = CR.CityID 
		LEFT JOIN StateMaster SMC WITH(NOLOCK) 
			ON SMC.StateID=CITYM.StateID
		 LEFT JOIN StateMaster SM WITH(NOLOCK) 
			ON SM.StateID = CR.StateID 
		 LEFT JOIN CountryMaster CM WITH(NOLOCK) 
			ON CM.CountryID = CR.CountryID
		 WHERE CandidateID=@CandidateID
			
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

