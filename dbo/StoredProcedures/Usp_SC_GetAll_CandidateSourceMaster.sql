  
CREATE PROCEDURE [Usp_SC_GetAll_CandidateSourceMaster]        
-- =============================================        
-- Author  :vishakha thorave     
-- Create date : 16/10/2024        
-- Description : Get All login types   
--Parameters : Exec Usp_SC_GetAll_CandidateSourceMaster    
-- =============================================   
AS        
BEGIN        
 BEGIN TRY        
  SET NOCOUNT ON;    
 SELECT   
 CandidateSourceMasterID,  
 SourceText    
 FROM CandidateSourceMaster WITH(NOLOCK)    
 WHERE IsActive = 1  
 Order BY SourceText ASC
 END TRY        
 BEGIN CATCH        
  EXEC dbo.Usperrorhandling;        
 END CATCH;        
END;

GO

