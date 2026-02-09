      
CREATE    PROCEDURE  [Usp_SC_JobSeeker_IU_PastEmployment]      
-- =============================================      
-- Author  : Haresh Kyada      
-- Create date : 09 SEPT 2022      
-- Description : Insert or Update job seeker Education      

--Update : 8-Aug-2025        
--Added New Column for Candidate Past Employment Source of Hiring 
--Change was done for CAB - 12008        
-- =============================================      
      
@CandidatePastEmploymentID INT=0      
,@CandidateID INT=0      
,@EmployerName VARCHAR(500)      
,@StartDate DATETIME      
,@EndDate DATETIME=NULL      
,@Location VARCHAR(500)=NULL      
,@JobTitle VARCHAR(500)=NULL      
,@CandidateDescription VARCHAR(2000)=NULL      
,@IsCurrentlyWorkingHere BIT=0      
,@CareerBreakTypeID INT=NULL      
,@CompanyID INT=1      
,@IsWorkRemotely  BIT = 0   
,@SourceHiringID INT = NULL   
AS      
BEGIN       
 SET NOCOUNT ON;          
    BEGIN TRY        
        
  IF(@CandidateID>0)      
   BEGIN      
    IF (@CandidatePastEmploymentID=0)      
     BEGIN      
      INSERT INTO CandidatePastEmployment(EmployerName,StartDate,EndDate,Location,CandidateID,CompanyID,JobTitle,IsCurrentlyWorkingHere,CandidateDescription,CareerBreakTypeID,IsWorkRemotely,SourceHiringID )     
      VALUES(@EmployerName,@StartDate,@EndDate,@Location,@CandidateID,@CompanyID,@JobTitle,@IsCurrentlyWorkingHere,@CandidateDescription,@CareerBreakTypeID,@IsWorkRemotely,@SourceHiringID)      
      SET  @CandidatePastEmploymentID=IDENT_CURRENT('CandidatePastEmployment')      
     END      
    ELSE      
     BEGIN      
      UPDATE CandidatePastEmployment      
       SET EmployerName=@EmployerName      
        ,StartDate=@StartDate      
        ,EndDate=@EndDate      
        ,Location=@Location      
        ,JobTitle=@JobTitle      
        ,IsCurrentlyWorkingHere=@IsCurrentlyWorkingHere      
        ,CandidateDescription=@CandidateDescription      
        ,CareerBreakTypeID=@CareerBreakTypeID      
        ,IsWorkRemotely=@IsWorkRemotely    
         ,SourceHiringID=@SourceHiringID
      WHERE CandidatePastEmploymentID=@CandidatePastEmploymentID AND CandidateID=@CandidateID      
     END              
   END      
SELECT @CandidatePastEmploymentID;      
    END TRY      
    BEGIN CATCH      
        EXEC uspErrorHandling;      
    END CATCH;      
    SET NOCOUNT OFF;      
END;

GO

