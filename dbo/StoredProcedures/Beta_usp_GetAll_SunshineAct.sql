

CREATE PROCEDURE [Beta_usp_GetAll_SunshineAct] 
--=============================================
--Author		: Sweta Rana
--Created On	: 30/1/2019
--Description	: Get All SunshineAct List
--Parameters	: EXEC  [dbo].[Beta_usp_GetAll_SunshineAct] 1,1,20,'2019/02/01','2020/02/01'
--=============================================
	@CompanyID TINYINT=1,
	@PageNo INT = 1
	,@PageSize INT = 10
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(1)
			FROM EmploymentSunshineAct  WITH(NOLOCK)
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize
		IF @StartDate IS NULL
		BEGIN
			SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))
		END

		IF @EndDate IS NULL
		BEGIN
			SET @EndDate = GETDATE()
		END;
		

SELECT 
			ESA.SunshineActID,
			ESA.CandidateID,
			ESA.ProviderName,
			ESA.Address,
			ESA.City,
			ESA.State
		,ESA.ZipCode
      ,ESA.Credential
      ,ESA.PayeeName
      ,ESA.FedralTaxID
      ,ESA.CheckNumber
      ,ESA.PaymentDate
      ,ESA.PaymentAmount
      ,ESA.EventDetails
      ,ESA.CreatedBy
      ,ESA.CreatedDate
      ,ESA.ModifiedBy
      ,ESA.ModifiedDate
      ,ESA.CompanyID	
	  ,RM.RequirementCode
	  ,client.ClientName
	  ,client.ClientID
	  ,CM.CandidateID
	  ,RM.RequirementID
	  ,CM.CandidateName,
	COUNT(1) over() as TotalCount 
			FROM EmploymentSunshineAct ESA  WITH(NOLOCK)
			INNER JOIN EmploymentMaster EM  WITH(NOLOCK)
			ON ESA.CandidateID=EM.CandidateID
			INNER JOIN EmploymentOfferAcceptedTXN EOAT WITH(NOLOCK)
			ON EOAT.EmploymentMasterID=EM.EmploymentMasterID
			INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)
			ON OAT.OfferAcceptedTXNID=EOAT.OfferAcceptedTXNID
			INNER JOIN MultipleSelection MS WITH(NOLOCK)
			ON MS.MultipleSelectionID=OAT.MultipleSelectionID
			INNER JOIN Selection S WITH(NOLOCK)
			ON MS.SelectionID=s.SelectionID
			INNER JOIN vw_CandidateBasicDetail CM WITH(NOLOCK)
			ON  CM.CandidateID=ESA.CandidateID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)
			ON  RM.RequirementID=S.RequirementID
			INNER JOIN ClientMaster client WITH(NOLOCK)
			ON client.ClientID=RM.ClientID
			WHERE 
			ESA.CompanyID=@CompanyID
			--AND 
			--EOAT.IsEmployee=1
			AND
			CAST( ESA.PaymentDate AS DATE) 
								BETWEEN  CAST(ISNULL(@StartDate,ESA.PaymentDate) AS DATE)
									AND CAST(ISNULL(@EndDate, ESA.PaymentDate) AS DATE)
			ORDER BY ESA.SunshineActID ASC 
		--	Offset @firstRecord rows
		--FETCH NEXT @pageSize rows ONLY;


SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

