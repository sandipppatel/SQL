CREATE       PROCEDURE [dbo].[Usp_SC_GetAll_CandidateRecruiterAndHrNotes]                
-- =============================================                
-- Author  : Vishakha Thorave               
-- Create date : 18/10/2024                
-- Description : Get All Recruiter, HR, and Program Team notes              
-- Parameters : Exec Usp_SC_GetAll_CandidateRecruiterAndHrNotes 1313814        


--- Updation 
--1. Abhishek Thakur  08-Aug-2025  Added CandidateProgramteamNotes
-- =============================================            
@CandidateID INT = 0          
AS                
BEGIN                
 BEGIN TRY                
  SET NOCOUNT ON;             
        
  -- Candidate Notes          
  SELECT           
    CN.Notes,          
    CN.CreatedDate,          
    U.DisplayUserName AS CreatedBy          
  FROM CandidateNotes CN       
  INNER JOIN UserMaster U ON CN.CreatedBy = U.UserID        
  WHERE CN.CandidateID = @CandidateID;          
          
  -- HR Notes          
  SELECT        
    CASE         
        WHEN CHN.HRNotes LIKE '%=='         
             AND LEN(CAST(CHN.HRNotes AS VARCHAR(MAX))) <= 500        
        THEN dbo.AESDecrypt(CAST(CHN.HRNotes AS VARCHAR(MAX)))        
        ELSE CHN.HRNotes        
    END AS Notes,        
    CHN.CreatedDateTime AS CreatedDate,          
    U.DisplayUserName AS CreatedBy        
  FROM CandidateHrNotes CHN       
  INNER JOIN UserMaster U ON CHN.CreatedBy = U.UserID        
  WHERE CHN.CandidateID = @CandidateID;          
      
  -- Program Team Notes      
    SELECT       
    CPTN.ProgramTeamNotes As Notes,        
    CPTN.CreatedDateTime As CreatedDate,        
    U.DisplayUserName AS CreatedBy      
  FROM CandidateProgramTeamNotes CPTN        
  INNER JOIN UserMaster U ON CPTN.CreatedBy = U.UserID        
  WHERE CPTN.CandidateID = @CandidateID;        
         
 END TRY                
 BEGIN CATCH                
  EXEC dbo.Usperrorhandling;                
 END CATCH;                
END;

GO

