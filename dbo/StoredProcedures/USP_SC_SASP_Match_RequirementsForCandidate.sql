CREATE PROCEDURE [dbo].[USP_SC_SASP_Match_RequirementsForCandidate]        
-- =============================================                 
-- Author    : Aravindhan. R                   
-- Create date : 28-May-2025                
-- Description : Requirement Lists of SA_SP_Match to Candidate                 
-- Parameters : Exec [USP_SC_SASP_Match_RequirementsForCandidate] @PageNo = 1,@PageSize = 100, @CandidateID = 2774652,@CompanyID = 14     
--History Changes :      
--SRNo  Changed Date   Changed By  Description      
--  1   21/11/2025     Jaimin Patel open and pipelin requirements include in SA match list.  
   
-- ================================================        
--declare  
 @PageNo       INT = 1,            
 @PageSize     INT = 20,                    
 @CandidateID  INT = 0,        
 @CompanyID    INT = 1,    
 @IsDEMatch    BIT = 0    
AS        
BEGIN        
    BEGIN TRY        
        SET NOCOUNT ON;        
      
        DECLARE @FirstRec INT            
        SET @FirstRec = (@PageNo - 1) * @PageSize       
    
        IF @IsDEMatch = 1    
        BEGIN    
            SELECT     
                RM.RequirementID,    
                JC.JobTitle AS JobTitleText,    
                JC.JVID,    
                COUNT(1) OVER () AS TotalCount    
            FROM ResumeMatch RM WITH (NOLOCK)    
            INNER JOIN JobCollection JC WITH (NOLOCK)    
                ON JC.JobCollectionID = RM.RequirementID     
                AND JC.JVID IS NOT NULL    
            WHERE     
                RM.CandidateID = @CandidateID     
                AND RM.RequirementSourceID = 3     
            ORDER BY JC.JobTitle    
            OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY;    
        END    
        ELSE    
        BEGIN    
            SELECT DISTINCT         
                R.RequirementID,        
                R.RequirementCode,        
                JTM.JobTitleText,      
                COUNT(1) OVER () AS TotalCount      
            FROM ResumeMatch RM WITH (NOLOCK)          
            INNER JOIN RequirementMaster R WITH (NOLOCK)      
   ON R.RequirementID = RM.RequirementID     
                AND R.CompanyID = @CompanyID    
   INNER JOIN RequirementStatusTxn RSM WITH (NOLOCK)  ON RSM.RequirementID = RM.RequirementID                  
            LEFT JOIN JobTitleMaster JTM WITH (NOLOCK)         
                ON JTM.JobTitleID = R.JobTitleID        
            WHERE     
                RM.CandidateID = @CandidateID AND RSM.StatusID in (1,10)  
            ORDER BY R.RequirementCode DESC    
            OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY;    
        END    
    
    END TRY                  
    BEGIN CATCH                  
        EXEC dbo.uspErrorHandling;                  
    END CATCH;          
END

GO

