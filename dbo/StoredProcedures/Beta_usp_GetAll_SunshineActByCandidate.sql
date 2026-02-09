CREATE PROCEDURE [Beta_usp_GetAll_SunshineActByCandidate] 
--Author		: Sweta Rana
--Created On	: 4/2/2019
--Description	: Get All SunshineAct By Candidate ID
--Parameters	: EXEC  [dbo].[Beta_usp_GetAll_SunshineActByCandidate] 1,1241120,10948876
 @CompanyID TINYINT=1
,@CandidateID INT = 0
,@SelectionID INT =0


AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON

SELECT CM.CandidateName,RM.RequirementCode,client.ClientName,RM.RequirementID,CM.CandidateID,S.SelectionID,CR.ResumeID,RE.MedicalDegree,IsSunshine=(SELECT CASE WHEN COUNT(0) > 0 THEN 1 ELSE 0 END AS [Value]FROM CandidateFlag WITH(NOLOCK) where  CandidateID=S.CandidateID and FlagID=22)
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
			INNER JOIN CandidateResume CR WITH(NOLOCK)
			ON CR.CandidateID=CM.CandidateID
			INNER JOIN ResumeEducation RE WITH(NOLOCK) ON CR.ResumeID=RE.ResumeID
			WHERE CM.CandidateID=@CandidateID
			AND eTXN.CompanyID=@CompanyID
			AND S.SelectionID=@SelectionID


SELECT [SunshineActID]
      ,[CandidateID]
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
  WHERE CandidateID=@CandidateID
  AND CompanyID=@CompanyID
  

SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

