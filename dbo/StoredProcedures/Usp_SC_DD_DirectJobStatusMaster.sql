          
CREATE PROCEDURE [dbo].[Usp_SC_DD_DirectJobStatusMaster]          
-- =============================================        
-- Author:  Suchit Khunt        
-- Create date: 13-11-2025        
-- Description: Get dropdown data for direct job status master         
-- EXEC [Usp_SC_DD_DirectJobStatusMaster]        
-- =============================================         
AS          
BEGIN          
 BEGIN TRY          
  SET NOCOUNT ON;          
  SELECT DISTINCT    
            StatusName AS [text],    
            CAST(DirectJobStatusMasterID AS NVARCHAR(8)) AS [value] ,  
   SortNumber AS SortOrder  
        FROM DirectJobStatusMaster WITH (NOLOCK)    
        WHERE IsActive = 1    
        ORDER BY CAST(DirectJobStatusMasterID AS NVARCHAR(8))  ASC;    
 END TRY          
    BEGIN CATCH          
  EXEC uspErrorHandling          
 END CATCH          
END

GO

