---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
  
CREATE PROCEDURE [Beta_usp_CandidateEmailInbox_Communication]  
/*  
 Author  : Sweta Rana   
 Created date: 4-12-2018  
 Description : Candidate  
     Removed the flag   
     Added new @isarchived -- For gettting archived Data  
     Added new @isRangamcares -- for getting rangam cares data  
     Added new @SearchString -- for search  
  Parameters : EXEC  [dbo].[Beta_usp_CandidateEmailInbox_Communication]          
      @PageNo  = 1,    
      @PageSize  = 20,  
      @CandidateID  = 902535,  
      @isRangamcares=1,  
      @isArchived=1,  
      @SearchString = ''  
      ,@CompanyID =1,  
      @RoleID=1  
*/  
 (  
  
   
 @PageNo INT = 1  
 ,@PageSize INT = 10  
 ,@CandidateID INT = NULL  
 ,@isRangamcares bit=0  
 ,@isArchived bit=0  
 ,@SearchString varchar(100)=NULL  
 ,@CompanyID tinyint=0  
 ,@RoleID int=0  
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
      
  DECLARE @Inhouse INT =0  
  DECLARE @InHouseClientID INT=110  
    
  SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)   
   inner join UserPermission UM WITH(NOLOCK)  
    ON UM.PermissionID=P.PermissionID   
   WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@UserID  
     
  
  IF(@RoleID=23)  
   BEGIN  
    IF(@isArchived=1)  
     BEGIN  
      Select *,COUNT(1) OVER () AS TotalCount From (  
       SELECT DISTINCT rvc.EmailReceiveFromSvcID  
        ,rvc.EmailFrom  
        ,rvc.EmailBody  
        ,FORMAT(rvc.EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate  
        ,rvc.EmailSubject  
        ,RM.RequirementID  
        ,RM.RequirementCode  
        ,IsReply = CASE   
         WHEN (select count(0) from EmailSendReceiveTxn EST WITH (NOLOCK) where   
           EST.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
         and  EST.EmailStatusID = 1 )>0  
          THEN 1  
         ELSE 0  
         END  
        ,IsAttachementExist =  CASE WHEN (SELECT  
        Count(1) FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)  
       WHERE ESAT.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END  
       ,ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag  
       ,CandidateID=@CandidateID  
       --,COUNT(1) OVER () AS TotalCount  
       FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)  
       INNER JOIN EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK) ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
       LEFT OUTER JOIN EmailReceiveFromSvcRequirement rvcRe WITH (NOLOCK) ON rvcRe.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
       LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON rm.RequirementID = rvcRe.RequirementID  
       LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
       WHERE rvcCan.CandidateID = @CandidateID  
       --AND rvc.EmailFolderID=52  
       AND rvc.EmailFolderID not in (21)  
       AND rvcCan.CompanyID=@CompanyID  
       AND ((@Inhouse>0 AND 1=1)  
        OR( @Inhouse=0   
        AND (RM.ClientID<>@InHouseClientID  
        OR ISNULL(RM.RequirementID,0)=0  
        OR (RM.RequirementID IN (  
        (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)  
        union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID  
        union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)  
        ))))  
       AND ((@SearchString <> '""'  
       AND (contains((rvc.EmailSubject, rvc.EmailBody, rvc.EmailFrom),@SearchString)))             
        OR (@SearchString = '""' and 1=1))  
      UNION ALL  
  
      SELECT DISTINCT rvc.EmailReceiveFromSvcID  
       ,rvc.EmailFrom  
       ,rvc.EmailBody  
       ,FORMAT(rvc.EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate  
       ,rvc.EmailSubject  
       ,RM.RequirementID  
       ,RM.RequirementCode  
       ,IsReply = CASE   
        WHEN (select count(0) from EmailSendReceiveTxn EST WITH (NOLOCK) where   
          EST.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
        and  EST.EmailStatusID = 1 )>0  
         THEN 1  
        ELSE 0  
        END  
        , IsAttachementExist =  CASE WHEN (SELECT  
       Count(1) FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)  
      WHERE ESAT.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END  
       ,ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag  
       ,CandidateID=@CandidateID  
       --,COUNT(1) OVER () AS TotalCount  
      FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster rvc WITH (NOLOCK)  
      INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK) ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
      LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement rvcRe WITH (NOLOCK) ON rvcRe.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
      LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON rm.RequirementID = rvcRe.RequirementID  
      LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
      WHERE rvcCan.CandidateID = @CandidateID  
      AND rvc.CompanyID=@CompanyID  
      AND rvc.EmailFolderID not in (21)  
      AND ((@Inhouse>0 AND 1=1)  
       OR( @Inhouse=0   
       AND (RM.ClientID<>@InHouseClientID  
       OR ISNULL(RM.RequirementID,0)=0  
       OR (RM.RequirementID IN (  
       (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)  
       union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID  
       union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)  
       ))))  
      AND ((@SearchString <> '""'  
      AND (rvc.EmailSubject LIKE '%'+@SearchString+'%'  
      OR rvc.EmailBody LIKE '%'+@SearchString+'%'  
      OR rvc.EmailFrom LIKE '%'+@SearchString+'%'))  
      OR ((@SearchString = '""')  
      AND (1 = 1)))  
      )a  
      ORDER BY a.EmailReceiveFromSvcID DESC   
      OFFSET @FirstRec Rows  
	  FETCH NEXT @PageSize ROWS ONLY;  
     END  
    ELSE  
     BEGIN  
      SELECT DISTINCT rvc.EmailReceiveFromSvcID  
       ,rvc.EmailFrom  
       ,rvc.EmailBody  
       ,FORMAT(rvc.EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate  
       ,rvc.EmailSubject  
       ,RM.RequirementID  
       ,RM.RequirementCode  
       ,IsReply = CASE   
        WHEN (select count(0) from EmailSendReceiveTxn EST WITH (NOLOCK) where   
          EST.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
        and  EST.EmailStatusID = 1 )>0  
         THEN 1  
        ELSE 0  
        END  
        , IsAttachementExist =  CASE WHEN (SELECT  
       Count(1) FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)  
      WHERE ESAT.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END  
       ,ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag  
       ,CandidateID=@CandidateID  
       ,COUNT(1) OVER () AS TotalCount  
      FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)  
      INNER JOIN EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK) ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
      LEFT OUTER JOIN EmailReceiveFromSvcRequirement rvcRe WITH (NOLOCK) ON rvcRe.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
      LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON rm.RequirementID = rvcRe.RequirementID  
      LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
      WHERE rvcCan.CandidateID = @CandidateID  
      AND rvcCan.CompanyID=@CompanyID  
      AND rvc.EmailFolderID not in (21)       
      AND ((@Inhouse>0 AND 1=1)  
       OR( @Inhouse=0   
        AND (RM.ClientID<>@InHouseClientID  
        OR ISNULL(RM.RequirementID,0)=0  
        OR (RM.RequirementID IN (  
        (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)  
        union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID  
        union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)  
        ))))  
      AND ((@SearchString <> '""'  
      AND (contains((rvc.EmailSubject, rvc.EmailBody, rvc.EmailFrom),@SearchString)))             
      OR (@SearchString = '""' and 1=1))  
      ORDER BY  rvc.EmailReceiveFromSvcID  DESC OFFSET @FirstRec Rows  
      FETCH NEXT @PageSize ROWS ONLY;  
     END  
   END     
  ELSE  
   BEGIN  
    IF (@isRangamcares = 0)  
     BEGIN  
      IF(@isArchived=1)  
       BEGIN  
        Select *,COUNT(1) OVER () AS TotalCount From (SELECT DISTINCT rvc.EmailReceiveFromSvcID  
         ,rvc.EmailFrom  
         ,rvc.EmailBody  
         ,FORMAT(rvc.EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate  
         ,rvc.EmailSubject  
         ,RM.RequirementID  
         ,RM.RequirementCode  
         ,IsReply = CASE   
          WHEN (select count(0) from EmailSendReceiveTxn EST WITH (NOLOCK) where   
            EST.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
          and  EST.EmailStatusID = 1 )>0  
           THEN 1  
          ELSE 0  
          END  
         , IsAttachementExist =  CASE WHEN (SELECT  
        Count(1) FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)  
        WHERE ESAT.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END  
          ,ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag  
          ,CandidateID=@CandidateID  
          --,COUNT(1) OVER () AS TotalCount  
        FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)  
        INNER JOIN EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK) ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
        LEFT OUTER JOIN EmailReceiveFromSvcRequirement rvcRe WITH (NOLOCK) ON rvcRe.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
        LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON rm.RequirementID = rvcRe.RequirementID  
        LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
        WHERE rvcCan.CandidateID = @CandidateID  
        AND rvc.EmailFolderID not in (52, 21)  
        AND rvcCan.CompanyID=@CompanyID  
        AND ((@SearchString <> '""'  
        AND (contains((rvc.EmailSubject, rvc.EmailBody, rvc.EmailFrom),@SearchString)))             
        OR (@SearchString = '""' and 1=1))  
        AND ((@Inhouse>0 AND 1=1)  
         OR( @Inhouse=0   
         AND (RM.ClientID<>@InHouseClientID  
         OR ISNULL(RM.RequirementID,0)=0  
         OR (RM.RequirementID IN (  
         (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)  
         union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID  
         union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)  
         ))))  
       UNION ALL  
        SELECT DISTINCT rvc.EmailReceiveFromSvcID  
       ,rvc.EmailFrom  
         ,rvc.EmailBody  
         ,FORMAT(rvc.EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate  
         ,rvc.EmailSubject  
         ,RM.RequirementID  
         ,RM.RequirementCode  
         ,IsReply = CASE   
          WHEN (select count(0) from EmailSendReceiveTxn EST WITH (NOLOCK) where   
            EST.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
          and  EST.EmailStatusID = 1 )>0  
           THEN 1  
          ELSE 0  
          END  
          , IsAttachementExist =  CASE WHEN (SELECT  
        Count(1) FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)  
        WHERE ESAT.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END  
          ,ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag  
          ,CandidateID=@CandidateID  
          --,COUNT(1) OVER () AS TotalCount  
         FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster rvc WITH (NOLOCK)  
         INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK) ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
         LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement rvcRe WITH (NOLOCK) ON rvcRe.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
         LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON rm.RequirementID = rvcRe.RequirementID  
         LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
         WHERE rvcCan.CandidateID = @CandidateID  
         AND rvc.CompanyID=@CompanyID        
         AND ((@Inhouse>0 AND 1=1)  
          OR( @Inhouse=0   
          AND (RM.ClientID<>@InHouseClientID  
          OR ISNULL(RM.RequirementID,0)=0  
          OR (RM.RequirementID IN (  
          (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)  
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID  
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)  
          ))))  
         AND rvc.EmailFolderID not in (52, 21)  
         AND ((@SearchString <> '""'  
         AND (rvc.EmailSubject LIKE '%'+@SearchString+'%'  
         OR rvc.EmailBody LIKE '%'+@SearchString+'%'  
         OR rvc.EmailFrom LIKE '%'+@SearchString+'%'))  
         OR ((@SearchString = '""')  
         AND (1 = 1)))  
        )a        
        ORDER BY a.EmailReceiveFromSvcID DESC   
        OFFSET @FirstRec Rows  
		FETCH NEXT @PageSize ROWS ONLY;  
       END  
      ELSE  
       BEGIN  
        SELECT DISTINCT rvc.EmailReceiveFromSvcID  
         ,rvc.EmailFrom  
         ,rvc.EmailBody  
         ,FORMAT(rvc.EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate  
         ,rvc.EmailSubject  
         ,RM.RequirementID  
         ,RM.RequirementCode  
         ,IsReply = CASE   
          WHEN (select count(0) from EmailSendReceiveTxn EST WITH (NOLOCK) where   
            EST.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
          and  EST.EmailStatusID = 1 )>0  
           THEN 1  
          ELSE 0  
          END  
          , IsAttachementExist =  CASE WHEN (SELECT  
         Count(1) FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)  
        WHERE ESAT.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END  
          ,ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag  
          ,CandidateID=@CandidateID  
          ,COUNT(1) OVER () AS TotalCount  
        FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)  
        INNER JOIN EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK) ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
        LEFT OUTER JOIN EmailReceiveFromSvcRequirement rvcRe WITH (NOLOCK) ON rvcRe.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
        LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON rm.RequirementID = rvcRe.RequirementID  
        LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
        WHERE rvcCan.CandidateID = @CandidateID  
        AND rvcCan.CompanyID=@CompanyID  
        AND ((@Inhouse>0 AND 1=1)  
         OR( @Inhouse=0   
         AND (RM.ClientID<>@InHouseClientID  
         OR ISNULL(RM.RequirementID,0)=0  
         OR (RM.RequirementID IN (  
         (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)  
         union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID  
         union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)  
         ))))  
        AND rvc.EmailFolderID not in (52,21)       
        AND ((@SearchString <> '""'  
        AND (contains((rvc.EmailSubject, rvc.EmailBody, rvc.EmailFrom),@SearchString)))             
        OR (@SearchString = '""' and 1=1))  
        ORDER BY rvc.EmailReceiveFromSvcID  DESC OFFSET @FirstRec Rows  
        FETCH NEXT @PageSize ROWS ONLY;  
       END  
     END  
    ELSE  
     BEGIN  
      IF(@isArchived=1)  
       BEGIN  
        Select *,COUNT(1) OVER () AS TotalCount From (SELECT DISTINCT rvc.EmailReceiveFromSvcID  
         ,rvc.EmailFrom  
         ,rvc.EmailBody  
         ,FORMAT(rvc.EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate  
         ,rvc.EmailSubject  
         ,RM.RequirementID  
         ,RM.RequirementCode  
         ,IsReply = CASE   
          WHEN (select count(0) from EmailSendReceiveTxn EST WITH (NOLOCK) where   
            EST.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
          and  EST.EmailStatusID = 1 )>0  
           THEN 1  
          ELSE 0  
          END  
          , IsAttachementExist =  CASE WHEN (SELECT  
        Count(1) FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)  
        WHERE ESAT.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END  
         ,ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag  
         ,CandidateID=@CandidateID  
         --,COUNT(1) OVER () AS TotalCount  
        FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)  
        INNER JOIN EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK) ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
        LEFT OUTER JOIN EmailReceiveFromSvcRequirement rvcRe WITH (NOLOCK) ON rvcRe.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
        LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON rm.RequirementID = rvcRe.RequirementID  
        LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
        WHERE rvcCan.CandidateID = @CandidateID  
        AND rvc.EmailFolderID not in (52,21)  
        AND rvcCan.CompanyID=@CompanyID  
        AND ((@Inhouse>0 AND 1=1)  
          OR( @Inhouse=0   
          AND (RM.ClientID<>@InHouseClientID  
          OR ISNULL(RM.RequirementID,0)=0  
          OR (RM.RequirementID IN (  
          (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)  
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID  
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)  
          ))))  
        AND ((@SearchString <> '""'  
        AND (contains((rvc.EmailSubject, rvc.EmailBody, rvc.EmailFrom),@SearchString)))             
        OR (@SearchString = '""' and 1=1))  
  
       UNION ALL  
        SELECT DISTINCT rvc.EmailReceiveFromSvcID  
         ,rvc.EmailFrom  
         ,rvc.EmailBody  
         ,FORMAT(rvc.EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate  
         ,rvc.EmailSubject  
         ,RM.RequirementID  
         ,RM.RequirementCode  
         ,IsReply = CASE   
          WHEN (select count(0) from EmailSendReceiveTxn EST WITH (NOLOCK) where   
            EST.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
          and  EST.EmailStatusID = 1 )>0  
           THEN 1  
          ELSE 0  
          END  
          , IsAttachementExist =  CASE WHEN (SELECT  
         Count(1) FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)  
        WHERE ESAT.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END  
         ,ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag  
         ,CandidateID=@CandidateID         
         FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster rvc WITH (NOLOCK)  
         INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK) ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
         LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement rvcRe WITH (NOLOCK) ON rvcRe.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
         LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON rm.RequirementID = rvcRe.RequirementID  
         LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
         WHERE rvcCan.CandidateID = @CandidateID  
         AND rvc.EmailFolderID not in (21)  
         AND rvc.CompanyID=@CompanyID  
         AND ((@Inhouse>0 AND 1=1)  
          OR( @Inhouse=0   
          AND (RM.ClientID<>@InHouseClientID  
          OR ISNULL(RM.RequirementID,0)=0  
          OR (RM.RequirementID IN (  
          (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)  
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID  
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)  
          ))))  
         AND ((@SearchString <> '""'  
         AND (rvc.EmailSubject LIKE '%'+@SearchString+'%'  
         OR rvc.EmailBody LIKE '%'+@SearchString+'%'  
         OR rvc.EmailFrom LIKE '%'+@SearchString+'%'))  
            OR ((@SearchString = '""')  
         AND (1 = 1)))  
         )a  
        ORDER BY a.EmailReceiveFromSvcID DESC   
        OFFSET @FirstRec Rows  
		FETCH NEXT @PageSize ROWS ONLY;  
       END  
      ELSE  
       BEGIN  
        SELECT DISTINCT rvc.EmailReceiveFromSvcID  
         ,rvc.EmailFrom  
         ,rvc.EmailBody  
         ,FORMAT(rvc.EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate  
         ,rvc.EmailSubject  
         ,RM.RequirementID  
         ,RM.RequirementCode  
         ,IsReply = CASE   
          WHEN (select count(0) from EmailSendReceiveTxn EST WITH (NOLOCK) where   
            EST.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
          and  EST.EmailStatusID = 1 )>0  
           THEN 1  
          ELSE 0  
          END  
          , IsAttachementExist =  CASE WHEN (SELECT  
          Count(1) FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)  
         WHERE ESAT.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END  
          ,ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag  
          ,CandidateID=@CandidateID  
          ,COUNT(1) OVER () AS TotalCount  
        FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)  
        INNER JOIN EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK) ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
        LEFT OUTER JOIN EmailReceiveFromSvcRequirement rvcRe WITH (NOLOCK) ON rvcRe.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
        LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON rm.RequirementID = rvcRe.RequirementID  
        LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
        WHERE rvcCan.CandidateID = @CandidateID  
        AND rvc.EmailFolderID not in (21)  
        AND rvcCan.CompanyID=@CompanyID  
        AND ((@Inhouse>0 AND 1=1)  
        OR( @Inhouse=0   
        AND (RM.ClientID<>@InHouseClientID  
        OR ISNULL(RM.RequirementID,0)=0  
        OR (RM.RequirementID IN (  
        (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)  
        union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID  
        union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)  
        ))))   
        AND ((@SearchString <> '""'  
        AND (contains((rvc.EmailSubject, rvc.EmailBody, rvc.EmailFrom),@SearchString)))             
        OR (@SearchString = '""' and 1=1))  
        ORDER BY rvc.EmailReceiveFromSvcID DESC OFFSET @FirstRec Rows  
        FETCH NEXT @PageSize ROWS ONLY;  
       END  
     END  
   END  
 END TRY  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

