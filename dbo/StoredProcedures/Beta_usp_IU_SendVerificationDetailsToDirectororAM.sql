CREATE PROCEDURE [dbo].[Beta_usp_IU_SendVerificationDetailsToDirectororAM]                                                  
-- ===============================================                                                              
-- Author  : Srishti Gaur                                                              
-- Create date : 23-Jan-2025                                                              
-- Description : CABID:10796     
-- History: Modified by Drashti Patel on 16th May 2025, added CompanyID for ViewMaster table.  
-- ================================================                                                          
--DECLARE                                                        
    @selectionId INT  ,                                                                    
    @SenderUserIDs VARCHAR(255),                                                            
    @UserID INT,                                                            
    @IsDirectorValidation BIT ,                                                            
    @BillRateFromClient NUMERIC(9,2),                                                             
    @PayRateToCandidate NUMERIC(9,2),                                                  
    @FinalRate BIT,                                              
    @Submissionstage BIT ,                            
    @IsDSDValidation BIT            
 AS                                                        
BEGIN                                                  
     BEGIN TRY                                                    
    DECLARE                                                             
            @EmailTo VARCHAR(1000) = NULL,                                                            
            @EmailBCC VARCHAR(1000) = NULL,                                                            
            @EmailCC VARCHAR(1000) = NULL,                                                            
            @EmailSubject NVARCHAR(1000) = NULL,                                                            
            @EmailBody NVARCHAR(MAX) = NULL,                                                            
            @FromEmailID INT = NULL,                                                            
            @SenderUserID INT = NULL,                                                            
            @CompanyID TINYINT = NULL,                                                            
            @EID INT = 0,                                                          
            @RequirementID INT = NULL,                                                          
            @CandidateID INT = NULL,                                                          
            @DirectorName VARCHAR(255) = NULL,                                                          
            @CurrentUserEmail VARCHAR(255) = NULL,                                                          
            @CurrentUserName VARCHAR(255) = NULL,                                                          
            @PageLink VARCHAR(255) = NULL,                                                          
            @RangamCareerSiteUrl VARCHAR(500),                                                          
            @CandidateName VARCHAR(50),                                                    
            @SubmissionID INT,                                            
            @OfferAcceptedID INT,                                            
            @Designation VARCHAR(50),                                            
            @CurrencySymbol NVARCHAR(50),                                            
            @DisplayUserName VARCHAR(50),                                            
            @JobTitle VARCHAR(50),                                            
            @JobID INT,                                            
            @CommentByDirector VARCHAR(255),                                            
 @ActionDateTime DateTime,                                            
            @LastModifiedON DateTime,        
            @SenderID INT,                            
            @OtherUserName VARCHAR(255) = NULL,                            
            @DirectorDesignation VARCHAR(50),                          
            @NotificationID INT,                        
            @OtherEmailIDs VARCHAR(255) = NULL;                                                   
                          
  -- Set EmailTo value by splitting @SenderUserIDs                       
        SET @EmailTo = STUFF((                                                            
            SELECT ',' + UserEmail                                                            
            FROM UserMaster WITH (NOLOCK)                                                            
            WHERE UserID IN (                                
                SELECT CAST(Item AS INT)                                          
                FROM dbo.DelimitedSplit8K(@SenderUserIDs, ',')                      
                WHERE Item IS NOT NULL                                                            
            )                           
            FOR XML PATH(''), TYPE                                                            
        ).value('.', 'NVARCHAR(MAX)'), 1, 1, '');                                                                              
                              
WITH UserRoles AS (                            
    SELECT                             
        UserId,                            
        DisplayUserName,                            
        RoleID                            
    FROM UserMaster WITH (NOLOCK)                            
    WHERE UserId IN (                            
        SELECT CAST(Item AS INT)                            
        FROM dbo.DelimitedSplit8K(@SenderUserIDs, ',')                            
        WHERE Item IS NOT NULL                            
    )                            
)                            
SELECT                             
    @DirectorName = STUFF((                              
        SELECT ',' + DisplayUserName                              
        FROM UserRoles                              
        WHERE RoleID = 30                              
        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, ''),                            
                            
    @OtherUserName = STUFF((                              
        SELECT ',' + DisplayUserName                              
        FROM UserRoles                              
        WHERE RoleID NOT IN (                              
            SELECT DISTINCT RoleID FROM UserRoles WHERE RoleID = 30                              
        )                              
        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '');                            
                                             
   -- Set CurrentUserName and CurrentUserEmail from FromEmailMaster                                                            
        SELECT                                       
            @CurrentUserName = UserName,                                                            
            @CurrentUserEmail = Email                                              
        FROM FromEmailMaster FEM WITH (NOLOCK)                                              
  LEFT JOIN UserMaster UM WITH (NOLOCK)                                               
  ON UM.UserID = FEM.UserID                                            
        WHERE FEM.UserId = @UserID AND FEM.IsActive = 1 AND ClientAccountTypeID = 1;                                                  
                                                  
    -- Fetch RequirementID and CandidateID from Selection                                                            
        SELECT                                                             
         @RequirementID = RequirementID,                                                            
         @CandidateID = CandidateID,                                                            
         @CompanyID = CompanyID                     
        FROM Selection WITH (NOLOCK)                                                            
        WHERE SelectionId = @selectionId;                                                            
                                                            
   -- Fetch CandidateName  from CandidateMaster                                                            
  SELECT @CandidateName = (ISNULL(cm.FirstName, '') + CASE                                                             
                WHEN ISNULL(cm.MiddleName, '') = ''                
                THEN ''                                                              
                ELSE ' ' + ISNULL(cm.MiddleName, '')            
                END +  ' '                                                             
        + ISNULL(cm.LastName, ''))                                              
        FROM CandidateMaster cm WITH (NOLOCK)             
        WHERE CandidateID = @CandidateID ;                                                         
                                                  
   SET @CurrencySymbol = (SELECT top 1 CurrencySymbol from CurrencyMaster WITH (NOLOCK)   
      WHERE CountryID = (SELECT top 1 CountryID from CandidateMaster WITH (NOLOCK)   
       WHERE CandidateID = @CandidateID )AND CurrencySymbol is not null ORDER BY 1 DESC);               
                           
     
        
         
                                            
  SELECT                             
  @JobTitle =JobTitleText ,                                               
  @JobID = JobTitleID                                               
  from JobTitleMaster WITH (NOLOCK)                     
  WHERE JobTitleID = (SELECT top 1 JobTitleID FROM RequirementMaster WITH (NOLOCK) WHERE RequirementID = @RequirementID);                                            
                                        
       SET @EmailSubject = CASE                         
    WHEN @FinalRate = 1 AND @Submissionstage = 1 THEN                                               
        'Approval Required for Exception Rate Validation at Submission Stage'                                              
    WHEN @FinalRate = 1 AND @Submissionstage = 0 THEN                                               
        'Approval Required for Exception Rate Validation at Offer Stage'                                              
    ELSE                                      
 'Exception Rate Validation Approved for Requirement ' + CAST(@RequirementID AS VARCHAR) + ' and ' + isnull(@JobTitle,'')                                  
END;                                              
                                                 
                                                  
  -- Set PageLink dynamically               
            
   SELECT @RangamCareerSiteUrl = KeyValue FROM AppConfig WITH (NOLOCK) WHERE CompanyID = 1 AND KeyText = 'TalentArbor.SiteURL';                                                          
   SET @RangamCareerSiteUrl = RTRIM(@RangamCareerSiteUrl);               
             
                
                
IF @Submissionstage = 1                                              
BEGIN                                              
    SET @SubmissionID =                                               
        (SELECT top 1 SubmissionID                                               
         FROM Submissiontxn WITH (NOLOCK)                                                 
         WHERE MultipleselectionID =                                               
             (SELECT top 1 MultipleSelectionID                                               
              FROM Multipleselection WITH (NOLOCK)                                               
              WHERE SelectionID = @SelectionID AND ActionTaken = 3));                                           
END                                              
ELSE                                              
BEGIN                                              
    SET @OfferAcceptedID =                                               
        (SELECT top 1 OfferAcceptedID      
         FROM OfferAcceptedTXN WITH (NOLOCK)                                               
         WHERE MultipleselectionID =                                               
             (SELECT  top 1  MultipleSelectionID                                               
              FROM Multipleselection WITH (NOLOCK)                                               
              WHERE SelectionID = @SelectionID AND ActionTaken = 7));                                              
END;                                              
                                   
 -- Construct the PageLink with proper handling of null values                 
  --BEGIN              
  -- SET @PageLink =                                               
  --CASE                                               
  --      WHEN @Submissionstage = 1 THEN                                              
  --          @RangamCareerSiteUrl + '/Stages/Submission/' + CAST(ISNULL(@SubmissionID, 0) AS VARCHAR) +                                                          
  --          '?selid=' + CAST(ISNULL(@SelectionID, 0) AS VARCHAR) +                                                            
  --          '&cid=' + CAST(ISNULL(@CandidateID, 0) AS VARCHAR) +                                                            
  --          '&rid=' + CAST(ISNULL(@RequirementID, 0) AS VARCHAR) +                                                            
  --          '&aid=3' + '&fromemaillnk=true'               
  --      ELSE                                              
  --          @RangamCareerSiteUrl + '/Stages/OfferAccepted/' + CAST(ISNULL(@OfferAcceptedID, 0) AS VARCHAR) +                                                          
  --          '?selid=' + CAST(ISNULL(@SelectionID, 0) AS VARCHAR) +                                           
  --          '&cid=' + CAST(ISNULL(@CandidateID, 0) AS VARCHAR) +                                                            
  --          '&rid=' + CAST(ISNULL(@RequirementID, 0) AS VARCHAR) +                                                            
  --          '&aid=7' + '&fromemaillnk=true'                                             
  --END;               
  --END              
  BEGIN              
   SET @PageLink =                                               
    CASE                                               
        WHEN @Submissionstage = 1 THEN                                              
            @RangamCareerSiteUrl + 'TalentManagement/Stages/Submission' +                                                          
            '?selid=' + CAST(ISNULL(@SelectionID, 0) AS VARCHAR) +                                                            
            '&cid=' + CAST(ISNULL(@CandidateID, 0) AS VARCHAR) +                                                            
            '&rid=' + CAST(ISNULL(@RequirementID, 0) AS VARCHAR) +                                                            
            '&aid=3' + '&fromemaillnk=true'                                              
        ELSE                                              
            @RangamCareerSiteUrl + 'TalentManagement/Stages/OfferAccepted' +                                                          
            '?selid=' + CAST(ISNULL(@SelectionID, 0) AS VARCHAR) +                                           
            '&cid=' + CAST(ISNULL(@CandidateID, 0) AS VARCHAR) +                                                            
            '&rid=' + CAST(ISNULL(@RequirementID, 0) AS VARCHAR) +                                                            
            '&aid=7' + '&fromemaillnk=true'                                             
  END;               
END              
                                             
                                                      
   -- Prepare EmailBody                         
        SET @EmailBody = CASE WHEN @FinalRate = 1 THEN                                                             
      (SELECT ViewContent FROM ViewMaster WITH (NOLOCK) WHERE ViewName = 'ApprovalRequiredExceptionRateValidation' and CompanyID = @CompanyID)                                                
       ELSE                                                             
      (SELECT ViewContent FROM ViewMaster WITH (NOLOCK) WHERE ViewName = 'ExceptionRateValidationApproved' and CompanyID = @CompanyID)                                                            
       END;                                                            
        SET @EmailBody = CASE WHEN @FinalRate = 1                                                             
       THEN REPLACE(@EmailBody, '#Director#', isnull(@DirectorName,''))                        
       ELSE       
       REPLACE(@EmailBody, '#Director#', isnull(@DirectorName,''))                                                            
       END;                                                          
                              
                              
SET @SenderID = @UserID;                            
                            
 -- Insert email notification details into history                                                        
        INSERT INTO SendRateUpdateEmailNotificationTxn                                                            
            (SelectionId, ActionDateTime, EmailNotificationToUserId, SenderID, ReceiverID , BillRateFromClient , PayRateToCandidate , IsDirectorValidation,IsDSDValidation )           
      VALUES                                                            
            (@selectionId, GETDATE(), @EID, @SenderID, @SenderUserIDs , @BillRateFromClient , @PayRateToCandidate ,@IsDirectorValidation , @IsDSDValidation);                           
                             
                          
      SET @NotificationID = (SELECT TOP 1 NotificationID FROM SendRateUpdateEmailNotificationTxn WITH (NOLOCK) ORDER BY ActionDateTime DESC);                          
                            
IF(@SubmissionStage = 1)                
BEGIN                            
WITH LatestEntry AS (                              
    SELECT SenderID, ROW_NUMBER() OVER (PARTITION BY SelectionID ORDER BY NotificationID DESC) AS RowNum                              
    FROM SendRateUpdateEmailNotificationTxn WITH (NOLOCK)                              
    WHERE SelectionID = @SelectionID AND isdsdvalidation = 0                              
)                              
SELECT @UserID = SenderID FROM LatestEntry WHERE RowNum = 1;                            
END                            
ELSE                            
BEGIN                            
   SET @UserID  =  (select top 1 SENDERID FROM SendRateUpdateEmailNotificationTxn WITH (NOLOCK)   
  WHERE SelectionID = @SelectionID and isdsdvalidation=0 ORDER BY 1 DESC);                            
END                            
                            
                            
   ---Set Designation-----------------------------------------------------------                            
 SET @Designation = (SELECT Top 1 RoleName from RoleMaster WITH (NOLOCK)   
    WHERE RoleID = (SELECT Top 1 RoleID from UserMaster WITH (NOLOCK) WHERE UserID = @UserID));                                
                             
 SET @DirectorDesignation = (                            
    SELECT rm.RoleName                            
    FROM                             
        (SELECT CAST(Item AS INT) AS UserId                            
         FROM dbo.DelimitedSplit8K(@SenderUserIDs, ',')                            
         WHERE Item IS NOT NULL) AS UserRoles                             
    JOIN UserMaster um ON UserRoles.UserId = um.UserId    
    JOIN RoleMaster rm ON um.RoleID = rm.RoleID                            
    WHERE rm.RoleID = 30                            
);                            
                                              
 ----set CommentByDirector,ActionDateTime,LastModifiedON -----------------------------------------                             
   SELECT TOP 1                              
   @CommentByDirector=CommentbyDirector,                                             
   @ActionDateTime=ActionDateTime,                                          
   @LastModifiedON = LastModifiedon                                   
FROM SendRateUpdateEmailNotificationTxn WITH(NOLOCK )                                          
WHERE SelectionID = @selectionId                                            
AND CommentbyDirector IS NOT NULL                            
ORDER BY ActionDateTime DESC;                              
                            
----Set DisplayUserName----------------------------------------                            
SELECT @DisplayUserName = FEM.DisplayUserName                                            
        FROM UserMaster FEM WITH (NOLOCK)                                     
   WHERE FEM.UserId = @UserID;                                
                             
 ----Set CommentByDirector----------------------------------------                            
                             
  IF @CommentByDirector IS NULL                                   
  SET @CommentByDirector = '--';                             
                          
  ----Set OtherEmailIDs----------------------------------------                         
                        
   SET @OtherEmailIDs =                         
    (SELECT STUFF((                        
        SELECT ' ; ' + U.UserEmail            
        FROM UserMaster U WITH(NOLOCK)                        
        WHERE EXISTS (                     
            SELECT 1                         
            FROM RequirementUserTxn R WITH(NOLOCK)                         
            WHERE R.RequirementID = @RequirementID                         
            AND U.UserID IN (R.TeamLead, R.RecruitingManager, R.SDMID)                        
        )                        
        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 3, ''));                     
                        
    ----Set ActionDateTime----------------------------------------                                      
 IF @ActionDateTime IS NULL                                            
 BEGIN                         
   SET @EmailBody = REPLACE(@EmailBody, '#DateTime#', ISNULL(CONVERT(NVARCHAR, @ActionDateTime, 120), '--'));                                            
   END                                            
   ELSE                                            
   BEGIN                                            
     SET @EmailBody = REPLACE(@EmailBody, '#DateTime#',@ActionDateTime);                                            
   END                
      ----Set Lastmodifiedon----------------------------------------                                      
    IF @LastModifiedON IS NULL                                            
 BEGIN                                            
   SET @EmailBody = REPLACE(@EmailBody, '#ModifiedOn#', ISNULL(CONVERT(NVARCHAR, @LastModifiedON, 120), '--'));                                          
   END                                            
ELSE                                            
   BEGIN                                            
     SET @EmailBody = REPLACE(@EmailBody, '#ModifiedOn#',@LastModifiedON);                                            
   END                          
                        
    ----Set EmailCC----------------------------------------                         
                        
IF @FinalRate = 0                           
BEGIN                             
    SET @EmailCC = 'RangamHR@rangam.com;compliance@rangam.com' +                          
        CASE                  
            WHEN @OtherEmailIDs IS NOT NULL AND @OtherEmailIDs <> ''                          
            THEN ';' + @OtherEmailIDs                          
            ELSE ''                          
        END;                          
END                          
ELSE                          
BEGIN                               
    SET @EmailCC = '';                          
END                          
 -------------------------------------------------------------                                    
                                        
  SET @EmailBody = REPLACE(@EmailBody, '#RequirementID#', @RequirementID)                                              
  SET @EmailBody = REPLACE(@EmailBody, '#CandidateName#', ISNULL(@CandidateName,''))                                              
  SET @EmailBody = REPLACE(@EmailBody, '#AM#', ISNULL(@DisplayUserName,''))                                 
  SET @EmailBody = REPLACE(@EmailBody, '#designation#', ISNULL(@Designation,''))                                              
  SET @EmailBody = REPLACE(@EmailBody, '#Symbol#', ISNULL(@CurrencySymbol,''))                                              
  SET @EmailBody = REPLACE(@EmailBody, '#BillRate#', ISNULL(@BillRateFromClient,''))                                               
  SET @EmailBody = REPLACE(@EmailBody, '#PayRate#', ISNULL(@PayRateToCandidate,''))                                              
  SET @EmailBody = REPLACE(@EmailBody, '#CommentByDirector#', ISNULL(@CommentByDirector, '--'));                                         
  SET @EmailBody = REPLACE(@EmailBody, '#JobTitle#', ISNULL(@JobTitle,''))                                                
  --SET @EmailBody = REPLACE(@EmailBody, '#JobID#', @JobID)                                 
  SET @EmailBody = REPLACE(@EmailBody, '#PageLink#', ISNULL(@PageLink,''));                                                            
  SET @EmailBody = REPLACE(@EmailBody, '#UserEmail#', ISNULL(@CurrentUserEmail, '--'));                                                            
  SET @EmailBody = REPLACE(@EmailBody, '#UserName#', ISNULL(@CurrentUserName, '--'));                               
  SET @EmailBody = REPLACE(@EmailBody, '#DirectorDesignation#', ISNULL(@DirectorDesignation,''));                                             
                                            
        
         
       IF @IsDirectorValidation = 1 and @EmailTo IS NOT NULL                  
    BEGIN                        
      EXEC [dbo].[Beta_usp_IU_EmailToCandidate]                                                              
          @FromEmailID = 1,                                                              
                                  @EmailTo = @EmailTo,                                 
                                  @EmailSubject = @EmailSubject,                                                              
                                  @EmailBody = @EmailBody,                                                              
                                  @EmailSentTypeID = 1,                              
                                  @CandidateID = @CandidateID,                                                
                                  @RequirementID = @RequirementID,                                                              
                                  @UserID = @SenderID,                                                              
                                  @CompanyID = @CompanyID                                       
                                  ,@CCTo = @EmailCC;                                      
                                                            
                                                            
  SET @EID = (Select TOP 1 EmailtoCandidateID From EmailToCandidate WITH(NOLOCK) ORDER BY EmailtoCandidateID DESC);                           
                           
  UPDATE SendRateUpdateEmailNotificationTxn SET EmailNotificationToUserId = @EID WHERE NotificationID = @NotificationID ;                          
                                                           
  IF @SubmissionID <> 0                                                                  
  BEGIN                                                                                          
  UPDATE SubmissionMaster                                                                      
     SET BillRateFromClient = @BillRateFromClient , PayRateToCandidate= @PayRateToCandidate                                                                          
  WHERE SubmissionID = @SubmissionID;                                                                   
  END;                                                    
                            
  IF @OfferAcceptedID <> 0                                                                  
  BEGIN                                                                                          
  UPDATE OfferAcceptedMaster                                                                           
     SET BillRateFromClient = @BillRateFromClient , PayRateToCandidate= @PayRateToCandidate                                                                        
  WHERE OfferAcceptedID = @OfferAcceptedID;                                                                   
  END;                          
    END                        
                                                                       
  select @EID;                                                            
  END TRY                                                  
  BEGIN CATCH                                                            
        -- Error handling procedure                                                            
        EXEC uspErrorHandling;                                        
    END CATCH                                                      
END;

GO

