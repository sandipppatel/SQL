CREATE PROCEDURE [Beta_usp_Get_OfferAcceptedContractTXN]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 02/04/2019
-- Description	: Insert/update Usp_Get_OfferAcceptedContractTXN
-- Parameters	: Exec [Beta_usp_Get_OfferAcceptedContractTXN]  1

--Updated By Sweta Rana
--Added InHouseConsultantHolidayTxn Table in Join
-- Added join for requirment for countryID for CAB 11159 By Drashti on 8th Jan 2025.
-- =============================================
@OfferAcceptedContractTxnID INT =0	
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		SELECT  ocTxn.OfferAcceptedContractTxnID
		,ContractOrOfferLetter
		,ocTxn.OfferAcceptedID
		,VendorID
		,ContractTypeID
		,SubContractTypeID
		,FileNames=ISNULL(CONCAT(NULLIF(CM.FirstName,''),+ '_' + CM.LastName),'Contract Letters')
		,PaidHolidays
		,VacationHolidays
		,ocTxn.PaymentCycleID
		,ISNULL(RM.CountryID,1) AS CountryID
		FROM OfferAcceptedContractTXN ocTxn WITH(NOLOCK)
			INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
				ON oTxn.OfferAcceptedID=ocTxn.OfferAcceptedID
			INNER JOIN EmploymentOfferAcceptedTxn ETxn WITH(NOLOCK) On ETxn.OfferAcceptedTXNID=oTxn.OfferAcceptedTXNID			
			--INNER JOIN  EmploymentOfferAcceptedTXN eTxn WITH(NOLOCK)
			--	ON eTxn.OfferAcceptedTXNID=oTxn.OfferAcceptedTXNID
			--INNER JOIN EmploymentMaster EM WITH(NOLOCK)
			--	ON em.EmploymentMasterID=eTxn.EmploymentMasterID
			inner join MultipleSelection ms with(nolock) 
					   on ms.MultipleSelectionID = oTxn.MultipleSelectionID
			inner join selection s with(nolock) 
					   on s.SelectionID = ms.SelectionID
			INNER JOIN CandidateMaster CM WITH(NOLOCK)
				ON cm.CandidateID=s.CandidateID
			INNER JOIN RequirementMaster RM WITH (NOLOCK)
				ON RM.RequirementID = S.RequirementID 
			LEFT JOIN InHouseConsultantHolidayTxn ICH WITH(NOLOCK) 
				ON ocTxn.OfferAcceptedContractTxnID=ICH.OfferAcceptedContractTxnID
		WHERE ocTxn.OfferAcceptedContractTxnID=@OfferAcceptedContractTxnID
		AND oTxn.CompanyID=@CompanyID

		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

