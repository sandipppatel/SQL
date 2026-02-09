CREATE PROCEDURE [dbo].[Beta_Usp_Work_Anniversary_Notification_HireConsultant]              
-- ===============================================              
-- Author  : Jaimin Patel              
-- Create date : 25-July-2025        
-- Description : To Send Work Anniversary Notification to Hired Consultant              
-- ================================================           
/*History    
Uncomment line no 126 when move on production and comment 127 line no code    
*/    
--declare        
@CompanyID TINYINT = 0              
AS              
BEGIN              
 BEGIN TRY               
              
 IF OBJECT_ID('tempdb..#tblCandidate')IS NOT NULL                    
    BEGIN                    
      DROP TABLE #tblCandidate                    
    END                    
                
  DECLARE @minCan INT                    
  DECLARE @maxCan INT                    
  DECLARE @CandidateID INT=0                    
  DECLARE @SelectionID INT=0                      
  Declare @Emailto varchar(255) = null                    
  Declare @CandidateName varchar(255) = null                    
  DECLARE @EmailSubjects varchar(1000) = null        
        
 ;WITH CTE AS(              
 SELECT DISTINCT         
   S.CandidateID,              
   S.CompanyID,              
   CM.Email,              
   CandidateName = ISNULL(FirstName,'') + ' ' + ISNULL(LastName,''),           
   Birthdate as CandidateBirthdate,        
   OAM.OfferAcceptedStartDate,        
   OAM.OfferAcceptedEndDate,        
   DATEDIFF(YEAR, OAM.OfferAcceptedStartDate, GETDATE()) AS CompletedYears,        
   EOAT.EmploymentOATXNID              
 FROM Selection S WITH (NOLOCK)              
 INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID              
 LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID              
 LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID              
 LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID              
 LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON OAT.OfferAcceptedTXNID = EOAT.EmploymentOATXNID              
 LEFT JOIN EmploymentProjectStatusDetail EPS WITH (NOLOCK) ON EPS.EmploymentOATXNID = EOAT.EmploymentOATXNID         
 LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOAT.EmploymentOATXNID        
 LEFT OUTER JOIN (              
   SELECT EmploymentOATXNID, EmploymentExpectedEndDate,              
          RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) AS destrank              
   FROM EmploymentEnd                
 ) a ON a.EmploymentOATXNID = EOAT.EmploymentOATXNID AND destrank = 1              
 INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID              
 WHERE EPS.EmploymentProjectStatusMasterID IN (1,10,11)              
   AND HSM.HiringStatusID = 2               
   AND (a.EmploymentExpectedEndDate > GETDATE() OR a.EmploymentExpectedEndDate IS NULL)        
   AND OAM.OfferAcceptedStartDate IS NOT NULL        
   AND DATEDIFF(YEAR, COALESCE(E.EmploymentStartDate, OAM.OfferAcceptedStartDate), GETDATE()) IN (1, 2, 3)        
    AND MONTH(COALESCE(E.EmploymentStartDate, OAM.OfferAcceptedStartDate)) = MONTH(GETDATE())        
    AND DAY(COALESCE(E.EmploymentStartDate, OAM.OfferAcceptedStartDate)) = DAY(GETDATE())        
)        
        
              
 SELECT CandidateID,Email,CandidateName,CandidateBirthdate,EmploymentOATXNID--*                    
  ,ROW_NUMBER() over (order by CandidateID) as rowid                     
   INTO #tblCandidate                    
 FROM CTE                  
              
  SELECT @minCan = 1, @maxCan = COUNT(rowid)                    
             FROM #tblCandidate                    
             WHILE (@maxCan >= @minCan)                    
                           BEGIN               
        DECLARE @RCUserID INT = 0              
        DECLARE @EmploymentOATXNID INT = 0           
              
        SELECT  @CandidateID = CandidateID                    
           ,@Emailto = Email                     
           ,@CandidateName = CandidateName              
           ,@EmploymentOATXNID = EmploymentOATXNID              
                                 FROM #tblCandidate                    
                                 WHERE rowId = @maxCan              
              
     SELECT TOP 1 @RCUserID = RCTeamMemberID FROM RCCaseMaster where EmploymentOATXNID = @EmploymentOATXNID Order by 1 DESC              
              
        IF OBJECT_ID('tempdb..#UserTemp') IS NOT NULL                
         BEGIN                
          DROP TABLE #UserTemp;                
         END;                
                
          CREATE TABLE #UserTemp                
          (                   
           Extension VARCHAR(5),                
           FromEmailID INT,                
           CurrentUserEmail VARCHAR(255),                
           CurrentUserName VARCHAR(50),                
           LoginUserEmail VARCHAR(50),                
           UserCellNo VARCHAR(20),                
           UserWorkPhone VARCHAR(20),                
     )              
                
        INSERT INTO #UserTemp EXEC Beta_usp_Get_UserSignatureByUserID @RCUserID, 1, 1                 
                          
        DECLARE @CurrentUserEmail VARCHAR(255)=NULL                
        DECLARE @CurrentUserName VARCHAR(50)=''                
        DECLARE @LoginUserEmail VARCHAR(50)=''                
        DECLARE @UserCellNo VARCHAR(20)=NULL                
        DECLARE @UserWorkPhone VARCHAR(20)=NULL                
              
          SELECT @CurrentUserEmail=CurrentUserEmail                
           ,@CurrentUserName=CurrentUserName                 
           ,@LoginUserEmail=LoginUserEmail                
           ,@UserCellNo=UserCellNo                
           ,@UserWorkPhone=UserWorkPhone                
           FROM #UserTemp              
                       
         DECLARE @EmailBodyCandidate VARCHAR(MAX)= NULL;                    
         SELECT @EmailBodyCandidate=ViewContent,@EmailSubjects = 'Celebrating Your Work Anniversary!' FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/AnniversaryWishesToConsultant.cshtml' AND CompanyID = 1                    
              
         SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate,'#CandidateName#',ISNULL(TRIM(@CandidateName),''))                             
           select @EmailBodyCandidate;            
         DECLARE @ATTACH AS Beta_AttachmentType;    
       
                    
         EXEC [dbo].[Beta_usp_IU_EmailToCandidate]                    
           @FromEmailID = 1,                    
           --@EmailTo = @EmailTo, --uncomment this line when move to production this SP     
     @EmailTo = 'Qateam@rangam.com;Vaibhaviraval@rangam.com;Jaiminpatel@rangam.com', -- comment this line when move to production this SP     
           @EmailSubject = @EmailSubjects,                    
           @EmailBody = @EmailBodyCandidate,                    
           @EmailSentTypeID = 1,                    
           @CandidateID = @CandidateID,                    
           @RequirementID = NULL,                    
           @UserID = 55,                    
           @EmailReceiveFromSvcID = NULL,                    
           @EmailStatusID = NULL,                    
           @IsInstantMail = 0,                    
           @CompanyID = 1,                    
           @ATTACH = @ATTACH;               
              
         SET @CandidateID = 0                    
         SET @maxCan = @maxCan - 1               
                       
       END              
END TRY              
 BEGIN CATCH              
  EXEC dbo.Usperrorhandling              
 END CATCH;              
END

GO

