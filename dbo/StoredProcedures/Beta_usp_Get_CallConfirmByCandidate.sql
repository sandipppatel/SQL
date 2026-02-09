

CREATE PROCEDURE [Beta_usp_Get_CallConfirmByCandidate]
-- =============================================
-- Author: HARESH KYADA
-- Create date	: 25-OCT-2018
-- Description	: Get Call Confirm Details
--Parameters	: Exec [Beta_usp_Get_CallConfirmByCandidate] @CompanyID=1,@CandidateID=10948855,@UserID=1081
-- =============================================
@CompanyID TINYINT=NULL,
@CandidateID INT = 0,
@UserID INT=0
,@AccountTypeID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT 
	CM.CandidateID
	,CM.Email
	,cm.CandidateName
	,cm.Home
	,cm.Work
	,cm.Mobile
	,CM.OtherPhoneNumber
	,CM.PortalNameID	
	FROM Beta_vw_Candidate_All_Detail CM WITH(NOLOCK)		
	WHERE CM.CandidateID=@CandidateID
		AND CM.CompanyID=@CompanyID
	

	SELECT RM.RequirementID,RM.RequirementCode,0 AS IsRequirementCode 
	FROM RequirementMaster RM WITH(NOLOCK)		
	INNER JOIN Selection S WITH(NOLOCK)		
		ON S.RequirementID=RM.RequirementID
	WHERE S.CandidateID=@CandidateID AND S.CompanyID=@CompanyID
	UNION ALL
	SELECT RM.RequirementID,RM.RequirementCode,1 AS IsRequirementCode 					
	FROM  RequirementMaster RM WITH (NOLOCK)
		INNER JOIN RequirementStatusTxn ST WITH (NOLOCK)
			ON St.RequirementID=RM.RequirementID AND st.StatusID IN(1,6)
		INNER JOIN ClientMaster CM WITH(NOLOCK)
			ON CM.ClientID=rm.ClientID AND CM.ClientAccountTypeID=@AccountTypeID
	WHERE NOT EXISTS (SELECT 1 FROM RequirementPipelinetxn WITH (NOLOCK)  
	WHERE PipeLinedRequirementID = RM.RequirementID)
	AND EXISTS (SELECT 1 FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID)
	AND RM.CompanyID=@CompanyID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

