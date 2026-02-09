  
  
CREATE PROCEDURE[dbo].[Usp_SC_GetAll_DepartmentMaster]     
-- =============================================    
-- Author:  Haresh Kyada    
-- Create date: 02/07/2022    
-- Description: Get All Department record    
-- Parameters: Exec Usp_SC_GetAll_DepartmentMaster 5    
    
-- Revised History:    
--  Name : Sunil Patel    
-- Date : 10th Dec 2022    
-- DESC : Link new table DepartmentClientTxn and filter with clientID    
    
-- Revised History:    
--  Name : Sunil Patel    
-- Date : 9th Feb 2023    
-- DESC : Add new field IsActive in where condition for filtering    
-- =============================================    
@ClientID INT=0    
AS    
     BEGIN             
         SET NOCOUNT ON;    
         BEGIN TRY    
             SELECT D.DepartmentID    
    ,D.DepartmentName     
    ,D.DepartmentDescription     
    ,D.CompanyID    
             FROM DepartmentMaster D WITH (NOLOCK)     
    LEFT JOIN DepartmentClientTxn DC WITH (NOLOCK)  ON D.DepartmentID = DC.DepartmentID    
    WHERE DC.ClientID=@ClientID AND DC.IsActive = 1    
       ORDER BY DepartmentName ASC;    
         END TRY    
         BEGIN CATCH    
             EXEC USP_SC_ErrorHandling;    
         END CATCH;    
     SET NOCOUNT OFF;    
     END;

GO

