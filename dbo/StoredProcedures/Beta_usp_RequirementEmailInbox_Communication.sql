CREATE PROCEDURE [dbo].[Beta_usp_RequirementEmailInbox_Communication]    
/*    
 Author  : Sweta Rana     
 Created date: 15-11-2018    
 Description : Requirement     
     Removed the flag     
     Added new @isarchived -- For gettting archived Data    
     Added new @isRangamcares -- for getting rangam cares data    
     Added new @SearchString -- for search    
  Parameters : EXEC  [dbo].[Beta_usp_RequirementEmailInbox_Communication]     
          
      @PageNo  = 1,      
      @PageSize  = 20,    
      @RequirementID  = 46050,    
      @isRangamcares=1,    
      @isArchived=1,    
      @SearchString = '',    
      @CompanyID =1,    
      @RoleID=1    
  --1.  Sunil Jadhav       10-Sept-2025    Hide RW Candidate due to security reasons   
   2  | Haresh Kyada | 30-NOV-2025  | RangamWorks Group policy apply for role    
*/    
 (    
    
 @PageNo INT = 1    
 ,@PageSize INT = 0    
 ,@RequirementID INT = NULL    
 ,@isRangamcares BIT=0    
 ,@isArchived BIT=0    
 ,@SearchString VARCHAR(100)=NULL    
 ,@CompanyID TINYINT=1    
 ,@RoleID INT=0    
 ,@UserID INT=0    
 )    
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON    
    
  DECLARE @FirstRec INT    
    
  SELECT @FirstRec = (@PageNo - 1) * @PageSize    
    
  IF(@SearchString IS NULL    
   OR @SearchString = '')    
    BEGIN    
    SET @SearchString = '""';    
    END;    
  DECLARE @RedeploymentCallTemplateID INT        
  SELECT @RedeploymentCallTemplateID = KEYValue FROM AppConfig       
  WHERE KeyText='CallConversation.RedeploymentCalls.TemplateID'       
      
  DECLARE @PermissionID INT;        
  SELECT @PermissionID = PermissionID        
  FROM UserPermission WITH (NOLOCK)        
  WHERE UserID = @UserID        
   AND PermissionID = (        
   SELECT KeyValue        
   FROM AppConfig WITH (NOLOCK)        
   WHERE KeyText = 'RangamWorks-Groups'        
   );        
  SET @PermissionID = ISNULL(@PermissionID, 0);       
      
  DECLARE @IsUserRole23 BIT = CASE WHEN @RoleID = 23 THEN 1 ELSE 0 END;      
  DECLARE @IsNotRangamCares BIT = CASE WHEN @IsRangamCares = 0 THEN 1 ELSE 0 END;      
     
  IF OBJECT_ID('tempdb..#EmailData') IS NOT NULL    
   DROP TABLE #EmailData;    
    
  CREATE TABLE #EmailData    
  (    
   EmailReceiveFromSvcID   BIGINT,    
   EmailTo                 NVARCHAR(500),    
   EmailFrom               NVARCHAR(500),    
   EmailReceiveDate        VARCHAR(20),    
   EmailSubject            NVARCHAR(500),    
   CandidateID             BIGINT,    
   CandidateName           NVARCHAR(200),    
   IsReply                 BIT,    
   IsAttachementExist      BIT,    
   RequirementID           INT,    
   EmailFolderID           INT,    
   AcknowledgeFlag         BIT    
  );    
      
  DECLARE @ExcludeFolderIds TABLE (ID INT);      
      
      
  -- Set folder exclusion based on logic      
  DECLARE @ExcludeFolderIdsList VARCHAR(MAX);      
  IF @IsRangamCares = 0 AND @RoleID != 23      
   INSERT INTO @ExcludeFolderIds(ID)      
   VALUES (21), (52);      
  ELSE      
   INSERT INTO @ExcludeFolderIds(ID)      
   VALUES (21);      
  INSERT INTO #EmailData    
  (    
   EmailReceiveFromSvcID,    
   EmailTo,    
   EmailFrom,    
   EmailReceiveDate,    
   EmailSubject,    
   CandidateID,    
   CandidateName,    
   IsReply,    
   IsAttachementExist,    
   RequirementID,    
   EmailFolderID,    
   AcknowledgeFlag    
  )    
  SELECT rvc.EmailReceiveFromSvcID    
    ,rvc.EmailTo    
    ,rvc.EmailFrom    
    ,FORMAT(rvc.EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate    
    ,rvc.EmailSubject    
    ,rvcCan.CandidateID    
    ,CandidateName=ISNULL(NULLIF(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),'--')      
    ,IsReply = CASE     
     WHEN (SELECT count(0) from EmailSendReceiveTxn EST WITH (NOLOCK) where     
       EST.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID    
      and  EST.EmailStatusID = 1)>0    
      THEN 1    
     ELSE 0    
     END    
    ,IsAttachementExist =  CASE WHEN (SELECT    
     Count(1) FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)    
WHERE ESAT.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END        
      ,RequirementID=@RequirementID    
      ,rvc.EmailFolderID    
    ,ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag    
  FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)    
  INNER JOIN EmailReceiveFromSvcRequirement rvcRe WITH (NOLOCK)     
   ON rvcRe.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID    
  LEFT OUTER JOIN EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK)     
   ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID    
  LEFT OUTER JOIN CandidateMaster cm WITH (NOLOCK)     
   ON cm.CandidateID = rvcCan.CandidateID      
  LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK)     
   ON EackF.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID      
  WHERE rvcRe.RequirementID = @RequirementID    
   AND rvc.EmailFolderID NOT IN (SELECT ID FROM @ExcludeFolderIds)      
   AND rvc.CompanyID=@CompanyID    
   AND ((@SearchString <> '""' AND (contains((rvc.EmailSubject, rvc.EmailBody, rvc.EmailFrom),@SearchString))    
    OR (contains( (CM.FirstName, CM.LastName, CM.Email, CM.Mobile), @SearchString)))    
    OR(@SearchString = '""' and 1=1))    
   AND (        
     (@PermissionID = 0 AND NOT EXISTS (        
      SELECT 1         
      FROM CandidateRangamworksTxn cr WITH (NOLOCK)        
      INNER JOIN EmailReceiveFromSvcCandidate CC WITH(NOLOCK)      
    ON CC.CandidateID=CR.CandidateID      
      WHERE cr.CompanyID = rvc.CompanyID AND   CC.EmailReceiveFromSvcID=RVC.EmailReceiveFromSvcID      
     ))        
   OR        
     (@PermissionID > 0 AND EXISTS (        
      SELECT 1         
      FROM CandidateRangamworksTxn cr WITH (NOLOCK)        
      INNER JOIN EmailReceiveFromSvcCandidate CC WITH(NOLOCK)      
    ON CC.CandidateID=CR.CandidateID      
      WHERE cr.CompanyID = rvc.CompanyID AND   CC.EmailReceiveFromSvcID=RVC.EmailReceiveFromSvcID      
     ))        
    )    
     
    
  IF @isArchived = 1      
   BEGIN      
    INSERT INTO #EmailData    
    (    
     EmailReceiveFromSvcID,    
     EmailTo,    
     EmailFrom,    
     EmailReceiveDate,    
     EmailSubject,    
     CandidateID,    
     CandidateName,    
     IsReply,    
     IsAttachementExist,    
     RequirementID,    
     EmailFolderID,    
     AcknowledgeFlag    
    )    
    
    SELECT rvc.EmailReceiveFromSvcID    
    ,rvc.EmailTo    
    ,rvc.EmailFrom    
    ,FORMAT(rvc.EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate    
    ,rvc.EmailSubject    
    ,rvcCan.CandidateID    
    ,CandidateName=ISNULL(NULLIF(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),'--')      
    ,IsReply = CASE     
     WHEN (SELECT count(0) from EmailSendReceiveTxn EST WITH (NOLOCK) where     
       EST.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID    
      and  EST.EmailStatusID = 1)>0    
      THEN 1    
     ELSE 0    
     END    
    ,IsAttachementExist =  CASE WHEN (SELECT    
     Count(1) FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)    
     WHERE ESAT.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END        
      ,RequirementID=@RequirementID    
      ,rvc.EmailFolderID    
    ,ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag    
    FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster rvc WITH (NOLOCK)    
    INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement rvcRe WITH (NOLOCK)     
     ON rvcRe.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID    
    LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK)     
     ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID    
    LEFT OUTER JOIN CandidateMaster cm WITH (NOLOCK)     
     ON cm.CandidateID = rvcCan.CandidateID     
    LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK)     
     ON EackF.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID    
    WHERE rvcRe.RequirementID = @RequirementID    
     AND rvc.EmailFolderID NOT IN (SELECT ID FROM @ExcludeFolderIds)      
     AND rvc.CompanyID=@CompanyID    
     AND ((@SearchString <> '""' AND (contains((rvc.EmailSubject, rvc.EmailBody, rvc.EmailFrom),@SearchString))    
      OR (contains( (CM.FirstName, CM.LastName, CM.Email, CM.Mobile), @SearchString)))    
      OR(@SearchString = '""' and 1=1))    
     AND (        
     (@PermissionID = 0 AND NOT EXISTS (        
     SELECT 1         
     FROM CandidateRangamworksTxn cr WITH (NOLOCK)        
     INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcCandidate CC WITH(NOLOCK)      
      ON CC.CandidateID=CR.CandidateID      
     WHERE cr.CompanyID = rvc.CompanyID AND   CC.EmailReceiveFromSvcID=RVC.EmailReceiveFromSvcID      
     ))        
     OR        
     (@PermissionID > 0 AND EXISTS (        
     SELECT 1         
     FROM CandidateRangamworksTxn cr WITH (NOLOCK)        
     INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcCandidate CC WITH(NOLOCK)      
      ON CC.CandidateID=CR.CandidateID      
     WHERE cr.CompanyID = rvc.CompanyID AND   CC.EmailReceiveFromSvcID=RVC.EmailReceiveFromSvcID      
     ))        
      );     
   END    
    
  SELECT *,COUNT(1) OVER () AS TotalCount    
  FROM #EmailData    
  ORDER BY EmailReceiveFromSvcID DESC     
   OFFSET @FirstRec Rows    
    
   FETCH NEXT @PageSize ROWS ONLY;    
     
 END TRY    
    
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH;    
END

GO

