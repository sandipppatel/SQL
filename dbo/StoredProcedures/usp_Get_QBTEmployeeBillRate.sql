CREATE PROCEDURE [usp_Get_QBTEmployeeBillRate]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 04-07-2017
	-- Description	: QBTEmployeeBillRate for individual Employee
	--Parameters	: Exec [usp_Get_QBTEmployeeBillRate] @@EmploymentMasterID=1
	-- =============================================
	@EmploymentOATXNID INT = 0
	,@flag INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF(@flag = 1)
		BEGIN				
			SELECT EM.BillRate AS SPBillRate ,UAM.UserEmail + ';Accounting@rangam.com' AS AMEmail , UTL.UserEmail AS TLEmail
				,UBDM.UserEmail AS BDMEmail
				,REPLACE(IsNULL(CM.FirstName,''),' ','') +' '+ rtrim(isnull(CM.LastName,'')) as EmployeeName
				,FCM.ClientName
			FROM EmploymentOfferAcceptedTXN EOAT WITH(NOLOCK) 
				 INNER JOIN Employment EM WITH(NOLOCK) ON EM.EmploymentOATXNID = EOAT.EmploymentOATXNID
				 INNER JOIN EmploymentMaster EMM WITH(NOLOCK) ON EMM.EmploymentMasterID = EOAT.EmploymentMasterID
				 INNER JOIN OfferAcceptedTXN OAT  WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOAT.OfferAcceptedTXNID
				 INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
				 INNER JOIN	Selection S WITH(NOLOCK) ON S.SelectionID = MS.SelectionID
				 INNER JOIN RequirementUserTxn RUT WITH(NOLOCK) ON RUT.RequirementID = S.RequirementID
				 INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = RUT.RequirementID
				 INNER JOIN FinanceSourceProsClientMapping FSCM WITH(NOLOCK) ON FSCM.ClientID = RM.ClientID
				 INNER JOIN FinanceClientMaster FCM WITH(NOLOCK) ON FCM.FinanceClientID = FSCM.FinanceClientID
				 INNER JOIN UserMaster UAM WITH(NOLOCK) ON UAM.UserID = RUT.AccountManager
				 INNER JOIN UserMaster UTL WITH(NOLOCK) ON UTL.UserID = RUT.TeamLead
				 LEFT JOIN RequirementBusinessDevelopmentManagerUserTxn RBDM WITH(NOLOCK) ON RBDM.RequirementID = RM.RequirementID
				 LEFT JOIN UserMaster UBDM WITH(NOLOCK) ON UBDM.UserID = RBDM.BDMUserID
				 INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
		Where  EOAT.EmploymentOATXNID = @EmploymentOATXNID

		OPTION (RECOMPILE);
		END

		ELSE IF(@flag = 2)
		BEGIN				
			SELECT TOP 1 ER.ExemptOverTimeRate AS SPBillRate ,UAM.UserEmail + ';Accounting@rangam.com' AS AMEmail , UTL.UserEmail AS TLEmail
				,UBDM.UserEmail AS BDMEmail
				,REPLACE(IsNULL(CM.FirstName,''),' ','') +' '+ rtrim(isnull(CM.LastName,'')) as EmployeeName
				,FCM.ClientName
			FROM EmploymentOfferAcceptedTXN EOAT WITH(NOLOCK) 
				 INNER JOIN Employment EM WITH(NOLOCK) ON EM.EmploymentOATXNID = EOAT.EmploymentOATXNID
				 INNER JOIN EmploymentRate ER WITH(NOLOCK) ON ER.EmploymentOATXNID = EM.EmploymentOATXNID
				 INNER JOIN EmploymentMaster EMM WITH(NOLOCK) ON EMM.EmploymentMasterID = EOAT.EmploymentMasterID
				 INNER JOIN OfferAcceptedTXN OAT  WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOAT.OfferAcceptedTXNID
				 INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
				 INNER JOIN	Selection S WITH(NOLOCK) ON S.SelectionID = MS.SelectionID
				 INNER JOIN RequirementUserTxn RUT WITH(NOLOCK) ON RUT.RequirementID = S.RequirementID
				 INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = RUT.RequirementID
				 INNER JOIN FinanceSourceProsClientMapping FSCM WITH(NOLOCK) ON FSCM.ClientID = RM.ClientID
				 INNER JOIN FinanceClientMaster FCM WITH(NOLOCK) ON FCM.FinanceClientID = FSCM.FinanceClientID
				 INNER JOIN UserMaster UAM WITH(NOLOCK) ON UAM.UserID = RUT.AccountManager
				 INNER JOIN UserMaster UTL WITH(NOLOCK) ON UTL.UserID = RUT.TeamLead
				 LEFT JOIN RequirementBusinessDevelopmentManagerUserTxn RBDM WITH(NOLOCK) ON RBDM.RequirementID = RM.RequirementID
				 LEFT JOIN UserMaster UBDM WITH(NOLOCK) ON UBDM.UserID = RBDM.BDMUserID
				 INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
		Where  EOAT.EmploymentOATXNID = @EmploymentOATXNID
		Order By ER.EmploymentRateID DESC

		OPTION (RECOMPILE);
		END
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

