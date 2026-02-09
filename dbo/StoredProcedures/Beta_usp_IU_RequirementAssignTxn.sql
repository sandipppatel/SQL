CREATE PROCEDURE [dbo].[Beta_usp_IU_RequirementAssignTxn]     
/*    
 Author  : Haresh    
 Created ON. : 25-10-2017    
 Description : Insert Or Update Requirement Assign to User    
 --------------------------------------------------------------
 Change History:-----------------------------------------------
 SrNo       Updated Date            UpdatedBy               Desc
 1       01 Sept 2025           Sandip PAtel.       Artie assings the candidates to Requirement and Email sent.
*/    
@CompanyID TINYINT=0    
,@CreatedOrModifiedID INT=0    
,@EmailBody VARCHAR(MAX)=NULL    
,@ATTACH RequirementAssignType READONLY    
AS    
  
BEGIN    
  BEGIN TRY    
 SET NOCOUNT ON    
  --send email notification for assign     
  DECLARE @url VARCHAR(1000)=NULL    
    
  SELECT TOP 1 @url=KeyValue from AppConfig where KeyText='TalentArbor.SiteUrl';    
  if @EmailBody IS NULL OR @EmailBody = ''  
  SELECT top 1 @EmailBody = TemplateFile from TemplateMaster where templatetitle = 'Sourcepros: New Requirement is Assign';  
  
    
  DECLARE @TblUserNotification TABLE    
   (    
     rowId INT identity,    
     requirementID int,    
     EmailBody varchar(max),    
     UserEmail varchar(max)         
   )    
  ;with cteTemp as( SELECT RM.requirementID    
    ,EmailBody=REPLACE(REPLACE(@EmailBody,'#ReqCode#',ISNULL(RM.RequirementCode,'-'))    
     ,'#pageLink#',@url+'TalentManagement/Requirement/Details/'+rtrim(ltrim(str(ISNULL(RM.RequirementID,'')))))    
     FROM RequirementMaster RM          
     inner join (    
      SELECT tt.requirementID    
       FROM @ATTACH TT    
       Group by TT.requirementID    
      ) SS on SS.requirementID=RM.RequirementID         
     )    
   INSERT @TblUserNotification(requirementID,EmailBody,UserEmail)    
   SELECT     
    tt.RequirementID    
    ,tt.EmailBody    
    ,STUFF((SELECT +';'+   um.UserEmail FROM UserMaster um WITH(NOLOCK)    
      INNER JOIN @ATTACH t on t.UserID=UM.UserID    
      LEFT JOIN RequirementAssignTxn RST WITH(NOLOCK)    
       ON rst.UserID=t.userid AND  RST.requirementID=t.RequirementID    
      WHERE um.IsActive=1     
       AND t.IsAssign=1    
       AND rst.UserID IS NULL    
       AND t.RequirementID=tt.RequirementID    
        FOR XML PATH('')    
        ), 1, 1, ''    
      )    
       
    FROM cteTemp tt        
  ----end of send notification    
  --Update assign user    
  UPDATE RequirementAssignTxn     
   SET IsRequirementAssignedActive=0       
  FROM @ATTACH AA    
  WHERE RequirementAssignTxn.RequirementID=AA.RequirementID     
   --AND RequirementAssignTxn.UserID=AA.UserID    
    
    
  --insert assign user     
  INSERT INTO RequirementAssignTxn(RequirementID    
   ,UserID    
   ,RequirementAssignDate    
   ,IsRequirementAssignedActive    
   ,PriorityID    
   ,CreatedBy    
   ,CreatedDate    
   ,CompanyID    
   ,SmartRank    
   ,IsPrimary)    
  SELECT AA.RequirementID    
   ,AA.UserID    
   ,GETDATE()    
   ,AA.IsAssign    
   ,1    
   ,@CreatedOrModifiedID    
   ,GETDATE()    
   ,@CompanyID    
   ,AA.SmartRank    
   ,AA.IsPrimary    
   FROM @ATTACH AA    
   LEFT JOIN RequirementAssignTxn RST     
    ON rst.UserID=Aa.UserID     
     AND  RST.requirementID=AA.RequirementID    
   WHERE rst.UserID IS NULL     
    AND AA.IsAssign=1    
  --================================    
    
  --Update assign user    
  UPDATE RequirementAssignTxn     
   SET IsRequirementAssignedActive=AA.IsAssign    
   ,IsPrimary = AA.IsPrimary    
   ,ModifiedBy=@CreatedOrModifiedID    
   ,ModifiedDate=GETDATE()     
  FROM @ATTACH AA    
  WHERE RequirementAssignTxn.RequirementID=AA.RequirementID     
   AND RequirementAssignTxn.UserID=AA.UserID    
  --=====================================================    
      
    
  --insert secondary TL and AM      
  INSERT INTO RequirementSecondaryUserTxn(RequirementID,TeamLeadID,AccountManagerID,CompanyID)      
  SELECT AA.RequirementID    
   ,TeamLeadID=ura.ParentUserID    
   ,AccountManagerID=uratl.ParentUserID    
   ,@CompanyID      
  FROM UserMaster UM WITH(NOLOCK)    
   INNER JOIN @ATTACH AA     
    ON AA.UserID=UM.UserID    
   INNER JOIN RequirementMaster RM WITH(NOLOCK)    
    on rm.RequirementID=AA.RequirementID    
   INNER JOIN ClientMaster CM WITH(NOLOCK)    
    on cm.ClientID=rm.ClientID    
    
   INNER JOIN UserCompanyTxn uct WITH(NOLOCK)     
    ON uct.UserID=um.UserID AND uct.ClientAccountTypeID=CM.ClientAccountTypeID    
       
   LEFT JOIN UserReportAuthority URA WITH(NOLOCK)     
    ON URA.UserID=um.UserID    
   inner join UserCompanyTxn uatl with(nolock)    
    on uatl.UserID=ura.ParentUserID and uatl.ClientAccountTypeID=cm.ClientAccountTypeID    
    
   LEFT JOIN UserReportAuthority URATL WITH(NOLOCK)    
    ON URATL.UserID=ura.ParentUserID     
       
   LEFT JOIN RequirementSecondaryUserTxn RSTU WITH(NOLOCK)    
    ON RSTU.RequirementID=AA.RequirementID AND RSTU.TeamLeadID=URA.ParentUserID    
  WHERE um.IsActive=1 AND RSTU.TeamLeadID IS NOT NULL AND aa.IsAssign=1    
   AND um.CompanyID=@CompanyID    
  --end of insert secondary TL and AM      
    
  --delete secondary TL and AM    
  DELETE DRSUT     
  FROM RequirementSecondaryUserTxn DRSUT     
   INNER JOIN UserReportAuthority ura WITH(NOLOCK)     
    ON DRSUT.TeamLeadID=ura.ParentUserID    
   INNER JOIN RequirementAssignTxn rat WITH(NOLOCK)    
    ON RAT.RequirementID=DRSUT.RequirementID AND ura.UserID=rat.UserID    
   INNER JOIN @ATTACH AA     
    ON AA.RequirementID=rat.RequirementID AND aa.IsAssign=0 AND rat.UserID=AA.UserID    
  WHERE IsRequirementAssignedActive=0    
   AND DRSUT.CompanyID=@CompanyID    
  --end of delete secondary TL and AM    
    
  --send notification    
  DECLARE @min INT,@max INT,@ReqID int,@usrID int    
    
  SELECT @min = MIN(rowid), @max = MAX(rowid)    
    FROM @TblUserNotification    
  WHILE (@min <= @max)    
   BEGIN    
    DECLARE @ID INT    
    DECLARE @Emailbd VARCHAR(MAX),@UserEmail VARCHAR(MAX)    
    
    SELECT @Emailbd = EmailBody,@UserEmail=UserEmail     
     FROM @TblUserNotification WHERE rowId = @min AND UserEmail IS NOt NULL    
        
    IF @UserEmail IS NOT NULL     
     BEGIN    
      EXEC Beta_usp_IU_EmailNotificationToUser     
       @EmailTo=@UserEmail,    
       @EmailBCC =NULL,    
       @EmailCC =NULL,    
       @EmailSubject ='New Requirement is Assign',    
       @EmailBody =@Emailbd,    
       @FromEmailID =NULL,    
       @SenderUserID=@CreatedOrModifiedID,    
       @CompanyID=@CompanyID,    
       @ID = @ID OUTPUT    
     END    
    SET @min=@min+1    
   END  
   
  --end of notification    

  -------Artie assings the candidates to Requirement and Email sent.
    DECLARE @Requirementlist Table (ID INT identity(1,1), RequirementID INT)
    INSERT INTO @Requirementlist(RequirementID)
    Select DISTINCT RequirementID from @ATTACH

    SET @min = 1
    SET @max = (Select max(ID) from @Requirementlist)
    WHILE @min <= @max
    BEGIN
        DECLARE @RequirementID int  = 0
        SELECT @RequirementID = RequirementID 
        FROM @Requirementlist Where ID = @min    
         EXEC dbo.USP_ML_I_AssessmentWithEmail
                  @RequirementID;  

        SET @min = @min + 1
    END

  END TRY    
  BEGIN CATCH    
    EXEC uspErrorHandling    
  END CATCH;    
END

GO

