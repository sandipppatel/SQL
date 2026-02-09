CREATE PROCEDURE [Beta_usp_Get_CareerBuilderCredentials] 
--===============================================
	--Author		: Shailesh Desai
	--Created ON.	: 03/March/2023
	--Description	: Career Builder Credential for API Request
	--Parameter		: exec [Beta_usp_Get_CareerBuilderCredentials]    
--===============================================
 
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	
	--SELECT CareerBuilderAccountID,UserEmail,Password FROM CareerBuilderAccountMaster WITH(NOLOCK)
	DECLARE @DailyLimit INT = 200,@CompanyID INT = 1;
	SELECT @DailyLimit = KeyValue  FROM AppConfig WITH(NOLOCK) WHERE KeyText='CareerBuilder.TakeEmailPerAccountLimit' and CompanyID = @CompanyID

	SELECT TOP 1 CareerBuilderAccountID,UserEmail,Password
			FROM CareerBuilderAccountMaster with(nolock)
			WHERE  ISActive=1 and CareerBuilderAccountID NOT IN (
				SELECT CareerBuilderAccountID
				FROM CareerBuilderAPICallTXN with(nolock)
				WHERE CAST(RequestDate AS DATE) = CAST(GETDATE() AS Date)
					AND IsClickUsed = 1
				GROUP BY CareerBuilderAccountID
				HAVING COUNT(*) >= @DailyLimit
			)
			
	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

