
CREATE PROCEDURE [USP_SC_Get_CandidateSubmittedJobs]
/*
Author		: Sunil Patel 
Created On	: 9th May 2022
Description	: Usp_RequirementMatches_Submission details...............
Parameters	: EXEC [dbo].[USP_SC_Get_CandidateSubmittedJobs]	@CandidateID=10452
*/
@CandidateID int =null	
,@CompanyID INT = 1
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		SELECT 			
			   RM.RequirementCode
			   ,MS.ActionTakenDate
			   ,Concat(ctm.CityName,',',stm.StateShortName,' ',zm.ZIPCode,' ',cttm.CountryShortName) AS FullAddress
			   ,JM.JobTitleText 
		FROM Selection S WITH (NOLOCK)
		INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
		INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
		INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID		
		LEFT JOIN JobTitleMaster JM with (NoLock)  on JM.JobTitleID = RM.JobTitleID 

		LEFT JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = RM.RequirementID
		LEFT JOIN AddressMaster am WITH (NOLOCK) ON rl.AddressID = am.AddressID
        LEFT JOIN ZIPCodeMaster zm WITH (NOLOCK) ON zm.ZIPCodeID = am.ZIPCodeID
        LEFT JOIN CityMaster ctm WITH (NOLOCK) ON ctm.CityID = zm.CityID
        LEFT JOIN StateMaster stm WITH (NOLOCK) ON stm.StateID = ctm.StateID
        LEFT JOIN CountryMaster cttm WITH (NOLOCK) ON stm.CountryID = cttm.CountryID
				
		WHERE SS.ActionID =3
			AND MS.ActionTaken=3
			AND S.CandidateID=@CandidateID	
			--AND ((@SubmissionStatus > 0 AND SM.SubmissionStatus = @SubmissionStatus) OR (@SubmissionStatus = 0 AND 1=1))
			AND ((@CompanyID <= 1 and 1=1) OR ( S.CompanyID = @CompanyID ))
		ORDER BY S.SelectionID ASC 
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

