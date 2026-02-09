CREATE      PROCEDURE [dbo].[Beta_usp_IU_Candidate_PastEmployment]        
-- =============================================        
-- Author  : Haresh Kyada        
-- Create date : 25-09-2018        
        
--Update : 8-9-2020        
--Added New Column for Candidate Past Employment Description        
--Change was done for Resume Format-CAB - 3145        
    
    
--Update : 8-Aug-2025        
--Added New Column for Candidate Past Employment Source of Hiring 
--Change was done for CAB - 12008        
-- =============================================        
 @CandidatePastEmploymentID INT=0        
,@EmployerName VARCHAR(500)=NULL        
,@StartDate DATETIME=NULL        
,@EndDate DATETIME=NULL        
,@Comments VARCHAR(1000)=NULL        
,@Location VARCHAR(500)=NULL        
,@JobTitle VARCHAR(500)=NULL        
,@CandidateID INT=0        
,@CompanyID TINYINT=0        
,@IsCurrentlyWorkingHere BIT = 0      
,@CandidatePastEmploymentDescription Varchar(MAX)=''        
,@SourceHiringID INT = NULL   
  
AS        
BEGIN        
 BEGIN TRY        
 SET NOCOUNT ON;        
 DECLARE @ID INT=0        
         
 IF(@CandidateID IS NOT NULL AND @CandidateID <> 0         
  AND @EmployerName IS NOT NULL         
  AND @StartDate IS NOT NULL )        
  BEGIN        
   IF(@CandidatePastEmploymentID=0)           
    BEGIN             
     IF NOT EXISTS(SELECT 1 FROM CandidatePastEmployment WITH (NOLOCK) WHERE EmployerName=RTRIM(LTRIM(@EmployerName)) AND CandidateID=@CandidateID)        
      BEGIN        
       INSERT INTO [dbo].[CandidatePastEmployment]        
        (         
         EmployerName        
         ,StartDate        
         ,EndDate        
         ,Comments        
         ,Location        
         ,JobTitle        
         ,CandidateID      
   ,IsCurrentlyWorkingHere      
         ,CompanyID        
         ,IsActive        
         ,PastEmploymentDescription        
           ,SourceHiringID    
        )          
       VALUES         
        (                    
         RTRIM(LTRIM(@EmployerName))        
          ,@StartDate        
          ,@EndDate        
          ,@Comments        
          ,RTRIM(LTRIM(@Location))        
          ,@JobTitle        
          ,@CandidateID      
    ,@IsCurrentlyWorkingHere      
          ,@CompanyID        
          ,1        
          ,@CandidatePastEmploymentDescription  
     ,@SourceHiringID        
        )         
       SET  @ID=IDENT_CURRENT('CANDIDATEPASTEMPLOYMENT')        
      END                  
    END        
   ELSE        
    BEGIN        
      UPDATE [dbo].[CandidatePastEmployment] SET         
      EmployerName=RTRIM(LTRIM(@EmployerName))        
      ,StartDate=@StartDate        
      ,EndDate=@EndDate        
      ,Comments=@Comments        
      ,Location=RTRIM(LTRIM(@Location))        
      ,JobTitle=@JobTitle        
      ,CandidateID=@CandidateID      
   ,IsCurrentlyWorkingHere=@IsCurrentlyWorkingHere      
      ,PastEmploymentDescription=@CandidatePastEmploymentDescription  
    ,SourceHiringID = @SourceHiringID         
     WHERE CandidatePastEmploymentID= @CandidatePastEmploymentID        
     SET  @ID=@CandidatePastEmploymentID        
    END           
  END          
 END TRY               
  BEGIN CATCH        
   EXEC dbo.uspErrorHandling         
  END CATCH;        
END

GO

