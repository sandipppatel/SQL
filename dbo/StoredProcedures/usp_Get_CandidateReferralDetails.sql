

CREATE PROCEDURE [usp_Get_CandidateReferralDetails]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 20-03-2017
	-- Description	: Candidate Referral When Hired
	--Parameters	: Exec [usp_Get_CandidateReferralDetails] @CandidateId=952679
	-- =============================================
	@CandidateId INT = 0,
	@RequirementID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT	CandidateReferredByID
				,CR.CandidateID
				,REPLACE(IsNULL(CM.FirstName,''),' ','') +' '+ rtrim(isnull(cm.LastName,'')) as CandidateName
				,ReferredName
				,ReferredEmail
				,ReferredPhone
				,ReferredRelationship
				,CMTR.ClientName AS ReferredClient
				,IIF(IsRCIEmployee=1,'Yes','No') AS [IsRCIEmployee]
				,RM.RequirementCode	
		FROM CANDIDATEREFERRAL CR	With(NOLOCK)
		Left JOIN Selection S ON S.CandidateID = CR.CandidateID
		LEFT JOIN RequirementMaster RM ON RM.RequirementID = s.RequirementID
		LEFT JOIN CandidateMaster CM ON CM.CandidateID = CR.CandidateID
          LEFT JOIN ClientMaster CMTR WITH(NOLOCK) ON CMTR.ClientID = CR.ClientID 
		WHERE CR.CandidateID = @CandidateId AND RM.RequirementID = @RequirementID
		AND (CR.ReferredName IS NOT NULL OR CR.ReferredPhone IS NOT NULL OR CR.ReferredEmail IS NOT NULL)
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

