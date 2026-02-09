

CREATE PROCEDURE [Beta_usp_Get_SunshineDetailsByID] 
--Author		: Sweta Rana
--Created On	: 30/1/2019
--Description	: Get Sunshine Act Details By ID
--Parameters	: EXEC  [dbo].[Beta_usp_Get_SunshineDetailsByID] 1,1,1241120
 @CompanyID TINYINT=1
,@SunshineActID INT = 0
,@CandiateID INT =0


AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON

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
      ,[PaymentDate]
      ,[PaymentAmount]
      ,[EventDetails]
      ,[CreatedBy]
      ,[CreatedDate]
      ,[ModifiedBy]
      ,[ModifiedDate]
      ,[CompanyID]
	  ,[City] as SunshineCityName
      ,[State] as SunshineStateName
      ,[ZipCode] as SunshineZIPCode
  FROM [dbo].[EmploymentSunshineAct] WITH(NOLOCK)
  WHERE SunshineActID=@SunshineActID
  AND CandidateID=@CandiateID
  AND CompanyID=@CompanyID
  

SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

