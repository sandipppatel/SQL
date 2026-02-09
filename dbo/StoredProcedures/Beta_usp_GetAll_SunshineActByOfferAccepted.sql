CREATE PROCEDURE [Beta_usp_GetAll_SunshineActByOfferAccepted] 
--Author		: Sweta Rana
--Created On	: 30/1/2019
--Description	: Get All SunshineAct By OfferAcceopted Transaction ID
--Parameters	: EXEC  [dbo].[Beta_usp_GetAll_SunshineActByOfferAccepted] 1,3068
 @CompanyID TINYINT=1
,@OfferAcceptedTxnID INT = 0


AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON

SELECT TOP 1 CM.CandidateName,RM.RequirementCode,client.ClientName,RM.RequirementID
FROM 
EmploymentOfferAcceptedTXN eTXN WITH(NOLOCK)					
			INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)
				ON OAT.OfferAcceptedTXNID=eTXN.OfferAcceptedTXNID
			INNER JOIN MultipleSelection MS WITH(NOLOCK)
				ON MS.MultipleSelectionID=OAT.MultipleSelectionID
			INNER JOIN Selection S WITH(NOLOCK)
				ON  MS.SelectionID=s.SelectionID
			INNER JOIN vw_CandidateBasicDetail CM WITH(NOLOCK)
				ON  CM.CandidateID=S.CandidateID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)
				ON  RM.RequirementID=S.RequirementID
			INNER JOIN ClientMaster client WITH(NOLOCK)
				ON client.ClientID=RM.ClientID
			WHERE eTXN.OfferAcceptedTXNID=@OfferAcceptedTxnID
			AND eTXN.CompanyID=@CompanyID


SELECT [SunshineActID]
      ,[OfferAceptedTxnID]
      ,[ProviderName]
      ,[Address]
      ,[City] as CityName
      ,[State] as StateName
      ,[ZipCode] as ZIPCode
      ,[Credential] as Credentials
      ,[PayeeName]
      ,[FedralTaxID]
      ,[CheckNumber]
      ,[PaymentDate] as PaymentDate
      ,[PaymentAmount]
      ,[EventDetails]
      ,[CreatedBy]
      ,[CreatedDate]
      ,[ModifiedBy]
      ,[ModifiedDate]
      ,[CompanyID]
  FROM [dbo].[EmploymentSunshineAct] WITH(NOLOCK)
  WHERE OfferAceptedTxnID=@OfferAcceptedTxnID
  AND CompanyID=@CompanyID
  

SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

