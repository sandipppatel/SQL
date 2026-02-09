
CREATE PROCEDURE [Usp_SC_Get_Candidate_Requirement]
-- =============================================
-- Author:		Sunil Patel
-- Create date:	2nd Sept 2022
-- Description:	Get Candidate Stages History based on requirement
-- EXEC Usp_SC_Get_Candidate_Requirement 33563,959274,190,2465
-- =============================================
-- Add the parameters for the stored procedure here
(
	@RequirementID INT = 0
	,@CandidateID INT = 0
	,@ClientID INT = 0	
	,@UserID INT = 0
)
AS
BEGIN
	BEGIN TRY
	    SET NOCOUNT ON;

		SELECT
			CM.FirstName
            ,CM.LastName
			,CM.Email
			,S.RequirementID
			,CM.CandidateID
			,S.SelectionID
			,AD.FullAddress
			,AD.AddressID
			,CLM.ClientName as CompanyName
			,(SELECT RequirementCode_Display FROM UDF_SC_GetRangamJobReqNo(@ClientID,@RequirementID)) RequirementCode
			,JT.JobTitleText AS JobTitle
			,vw_Add.CityName AS City
			,vw_Add.StateName AS State
				,(SELECT TOP 1 IT.InterviewID FROM InterviewTxn IT  WITH (NOLOCK) WHERE  IT.MultipleSelectionID IN (SELECT MultipleSelectionID FROM MultipleSelection MS WHERE S.SelectionID = MS.SelectionID)) AS InterviewID
			 FROM CandidateMaster CM WITH (NOLOCK) 
			INNER JOIN Selection S WITH (NOLOCK)
			ON S.CandidateID = CM.CandidateID
			INNER JOIN SingleSelection SS WITH (NOLOCK)
			ON SS.SelectionID = S.SelectionID						
			LEFT JOIN requirementMAster RM  WITH (NOLOCK)
			ON  S.RequirementID = RM.RequirementID
			LEFT JOIN ClientHiringManagerContactTxn CHMAD WITH(NOLOCK)
			ON CHMAD.ClientHiringManagerID=  (SELECT TOP 1 ClientHiringManagerID from ClientUserTxn where UserID = @UserID)
			LEFT JOIN [dbo].[vw_SC_AddressDetail] AD WITH(NOLOCK)
			ON AD.AddressID=CHMAD.AddressID
			LEFT OUTER JOIN ClientMaster CLM WITH (NOLOCK) 
			ON CLM.ClientID = RM.ClientID
			LEFT JOIN JobTitleMaster JT WITH (NOLOCK) 
			ON JT.JobTitleID = rm.JobTitleID
			LEFT JOIN RequirementLocation RL WITH (NOLOCK) 
			ON RL.RequirementID = rm.RequirementID
			LEFT JOIN AddressMaster AM WITH (NOLOCK) 
			ON RL.AddressID = AM.AddressID
		    LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK) 
			ON vw_add.AddressID=AM.AddressID						 		
		WHERE CM.CandidateID =@CandidateID
			AND S.RequirementID =@RequirementID
	    
		
	END TRY
	BEGIN CATCH
	    EXEC uspErrorHandling;
	END CATCH;
END;

GO

