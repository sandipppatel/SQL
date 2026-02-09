        
CREATE PROCEDURE [dbo].[Usp_SC_DD_CandidateProgramStatusMaster]            
-- =============================================          
-- Author:  Suchit Khunt          
-- Create date: 11-12-2025          
-- Description: Get dropdown data for program status       
-- EXEC [Usp_SC_DD_CandidateProgramStatusMaster]          
-- =============================================           
AS            
BEGIN            
 BEGIN TRY            
  SET NOCOUNT ON;            
  SELECT DISTINCT      
            StatusName AS [text],      
            CAST(CandidateProgramStatusMasterID AS NVARCHAR(8)) AS [value] ,    
         SortOrder   
        FROM CandidateProgramStatusMaster WITH (NOLOCK)      
        WHERE IsActive = 1      
        ORDER BY SortOrder  ASC;      
 END TRY            
    BEGIN CATCH            
  EXEC uspErrorHandling            
 END CATCH            
END

GO

