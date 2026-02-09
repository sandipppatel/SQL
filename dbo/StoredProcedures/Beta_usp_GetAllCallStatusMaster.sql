  
-- =============================================  
-- Author        : Final Patel  
-- Create date   : 2025-04-09  
-- Description   : Retrieve all active records from CallStatusMaster  
-- Parameters    : EXEC [dbo].[Beta_usp_GetAllCallStatusMaster]  
-- =============================================  
  
CREATE PROCEDURE [dbo].[Beta_usp_GetAllCallStatusMaster]  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    SELECT   
        CallStatusID,   
        CallStatusText,   
        IsActive  
    FROM CallStatusMaster WITH (NOLOCK)  
    WHERE IsActive = 1    
END;

GO

