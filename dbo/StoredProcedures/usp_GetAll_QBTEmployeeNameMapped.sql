

CREATE PROCEDURE [usp_GetAll_QBTEmployeeNameMapped]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 06-March-2018
	-- Description	: QBTEmployee Name MisMatch 
	--Parameters	: Exec [usp_GetAll_QBTEmployeeNameMapped] @ClientID = 23
	-- =============================================
	@ClientID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;				
		
	Select 
		EM.EmploymentMasterID
		,CONCAT(REPLACE(LTRIM(RTRIM(UPPER(CM.LastName))),CHAR(160),''),', ', REPLACE(LTRIM(RTRIM(UPPER(CM.FirstName))),CHAR(160),'')  ) AS SPCandidateName 
		,FCM.ClientName
		,OAM.OfferAcceptedStartDate
		,ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate) AS OfferAcceptedEndDate
		,EM.EmployeeName
		,ISNULL(EM.PayrollConsultantName,'--') AS PayrollConsultantName
		,EM.CandidateID
		,Count(0) Over() TotalCount
		from EmploymentMaster EM WITH(NOLOCK)
		Inner Join EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK) ON EOTxn.EmploymentMasterID = EM.EmploymentMasterID
		Inner Join OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOTxn.OfferAcceptedTXNID
		Inner join OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
		Inner Join MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
		Inner Join Selection S WITH(NOLOCK) ON S.SelectionID = MS.SelectionID
		Inner Join RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
		--Inner Join ClientMaster CL WITH(NOLOCK) ON CL.ClientID = RM.ClientID
		Inner Join FinanceSourceProsClientMapping FCMap WITH(NOLOCK) ON FCMap.ClientID = RM.ClientID
		Inner Join FinanceClientMaster FCM WITH(NOLOCK)	ON FCM.FinanceClientID = FCMap.FinanceClientID
		Inner Join CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID=S.CandidateID
		LEFT OUTER JOIN (SELECT EmploymentOATXNID , EmploymentExpectedEndDate AS EEDate
							 FROM EmploymentEnd ED WITH(NOLOCK) 
								where ModifiedDate = (Select Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
															Where ED.EmploymentOATXNID = ED1.EmploymentOATXNID GROUP BY ED1.EmploymentOATXNID)
						) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID --and enddate.destrank = 1
	Where FCMap.FinanceClientID = @ClientID
		AND MS.ActionTaken=7 
		--AND CL.ClientAccountTypeID = 1 
		--AND CL.ClientID <> 110 
		AND ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate) >= '2018-12-01'
		--AND IsEmployee = 1

		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

