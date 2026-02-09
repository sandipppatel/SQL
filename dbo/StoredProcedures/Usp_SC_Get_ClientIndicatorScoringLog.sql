
-- =============================================  
CREATE PROCEDURE [Usp_SC_Get_ClientIndicatorScoringLog] 
-- =============================================  
-- Author:  jaimin patel  
-- Create date: 20-01-2025  
-- Description: Get client indicator scoring log  
-- Exec Usp_SC_Get_ClientIndicatorScoringLog 190,'Direct Employer',1341
@ClientID AS INT = 0,  
@Source AS VARCHAR(100) = NULL,  
@UserID AS INT = 0  
AS  
BEGIN  
 SET NOCOUNT ON;  
 BEGIN TRY  
  SELECT TOP 1  
   CISL.ClientIndicatorScoringLogID  
     ,CISL.ClientID  
     ,CISL.Source  
     ,CISL.UserID  
     ,CISL.IsCompleted  
     ,CISL.startdate  
     ,CISL.enddate  
     ,CISL.IsActive  
  FROM ClientIndicatorScoringLog CISL WITH (NOLOCK)  
  WHERE CISL.ClientID = @ClientID  
  AND CISL.Source = @Source  
  AND CISL.UserID = @UserID  
  AND DATEADD(hour, 24, CISL.StartDate) > GETDATE()  
  ORDER BY startdate DESC  
 END TRY  
 BEGIN CATCH  
  IF @@trancount > 0  
   ROLLBACK TRANSACTION;  
  EXEC uspErrorHandling;  
 END CATCH;  
 SET NOCOUNT OFF;  
END

GO

