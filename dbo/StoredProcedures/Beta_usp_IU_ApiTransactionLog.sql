CREATE PROCEDURE [Beta_usp_IU_ApiTransactionLog]  
-- =============================================  
-- Author       : Brijesh  
-- Create date  : 26-Aug-2024  
-- EXEC         : Beta_usp_IU_ApiTransactionLog @UserId = 1, @ApiUrl = '', ...  
-- =============================================  
@UserId INT,  
@ApiUrl NVARCHAR(500),  
@RequestContent NVARCHAR(MAX) = NULL,  
@ResponseContent NVARCHAR(MAX) = NULL,  
@RequestTimestamp DATETIME,  
@ResponseTimestamp DATETIME,  
@TimespanInMilliseconds BIGINT,  
@StatusCode INT,  
@EmailReceiveFromSvcID INT,  
@ErrorMessage NVARCHAR(MAX) = NULL  
AS  
BEGIN  
    BEGIN TRY  
        SET NOCOUNT ON;  
  
        INSERT INTO [dbo].[ApiTransactionLog]  
        (  
            UserId,  
            ApiUrl,  
            RequestContent,  
            ResponseContent,  
            RequestTimestamp,  
            ResponseTimestamp,  
            TimespanInMilliseconds,  
            StatusCode,  
   EmailReceiveFromSvcID,  
            ErrorMessage  
        )  
        VALUES  
        (  
            @UserId,  
            @ApiUrl,  
            @RequestContent,  
            @ResponseContent,  
            @RequestTimestamp,  
            @ResponseTimestamp,  
            @TimespanInMilliseconds,  
            @StatusCode,  
   @EmailReceiveFromSvcID,  
            @ErrorMessage  
        );  
  
        SELECT SCOPE_IDENTITY() AS [LogId];  
    END TRY  
    BEGIN CATCH  
        EXEC dbo.Usperrorhandling;  
        SELECT 0;  
    END CATCH;  
END

GO

