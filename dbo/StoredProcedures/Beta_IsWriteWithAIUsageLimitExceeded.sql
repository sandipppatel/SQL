CREATE PROCEDURE [Beta_IsWriteWithAIUsageLimitExceeded]  
-- =============================================  
-- Author       : Brijesh  
-- Create date  : 26-Aug-2024  
-- EXEC         : Beta_usp_IU_ApiTransactionLog @UserId = 1, @ApiUrl = '', ...  
-- =============================================  
  
@EmailReceiveFromSvcID INT  
AS  
BEGIN  
    BEGIN TRY  
        SET NOCOUNT ON;  
     -- Check if there are more than 2 records with the same EmailReceiveFromSvcID and StatusCode = 200  
        IF (  
            SELECT COUNT(*)  
            FROM [dbo].[ApiTransactionLog] with (NOLOCK)  
            WHERE EmailReceiveFromSvcID = @EmailReceiveFromSvcID  
              AND StatusCode = 200 AND CAST(ResponseTimestamp AS DATE) = CAST(GETDATE() AS DATE)  
        ) >= 2  
        BEGIN  
            SELECT 1 AS Result; -- Usage limit exceeded  
        END  
        ELSE  
        BEGIN  
            SELECT 0 AS Result; -- Usage limit not exceeded  
        END  
    END TRY  
    BEGIN CATCH  
        EXEC dbo.Usperrorhandling;  
        SELECT 0;  
    END CATCH;  
END

GO

