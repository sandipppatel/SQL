
  
  
  
CREATE PROCEDURE [dbo].[Beta_usp_CandidateEmailOutbox_Communication]   
/*  
 Author  : Sweta rana   
 Created date: 20-11-20189  
 Description : Candidate Email Out box communication   
       
  Parameters : EXEC [dbo].[Beta_usp_CandidateEmailOutbox_Communication]   
      @IsRangamCares=1,   
      @PageNo  = 1,    
      @PageSize  = 20,  
      @CandidateID=2788559,  
      @IsArchived=1,  
      @SearchString='',  
      @ComapnyID=1,  
      @RoleID=1 ,
	  @UserID=1586
*/  
--DECLARE
  
 @IsRangamCares int=1,   
 @PageNo INT = 1,    
 @PageSize INT = 20,  
 @CandidateID int= NULL,  
 @IsArchived   INT = 0,  
 @SearchString varchar(4000)=NULL,  
 @ComapnyID INT=1  
 ,@RoleID int=1  
 ,@UserID int=0  
  
AS  
  
BEGIN  
  BEGIN TRY  
    SET NOCOUNT ON  
 DECLARE @FirstRec INT    
 SELECT @FirstRec = (@PageNo - 1) * @PageSize   
  
  DECLARE @Inhouse INT =0  
  DECLARE @InHouseClientID INT=110  
    
   SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)   
    inner join UserPermission UM WITH(NOLOCK)  
     ON UM.PermissionID=P.PermissionID   
    WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@UserID  
  
  
  
  IF(@SearchString IS NULL  
   OR @SearchString = '')  
    BEGIN  
    SET @SearchString = '""';  
    END;  
 IF(@RoleID=23)   
  BEGIN   
   IF(@IsArchived=1)  
    BEGIN  
     Select *,COUNT(1) OVER () AS TotalCount from (select etc.EmailToCandidateID  
      ,EmailTo=isnull(CM.Email,etc.EmailTo)  
      ,etc.EmailSubject  
      ,etc.EmailBody  
      ,FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate  
      ,FORMAT(etc.EmailSentDate , 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate  
      ,RM.RequirementID  
      ,rm.RequirementCode  
      ,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SentBy  
      ,CandidateID=@CandidateID   
       ,IsAttachementExist =  CASE WHEN (SELECT  
        Count(1) FROM EmailToCandidateAttachment ESAT WITH (NOLOCK)  
       WHERE ESAT.EmailToCandidateID = etc.EmailToCandidateID) > 0 THEN 1 ELSE 0 END  
      --,COUNT(1) over() as TotalCount  
     from EmailToCandidate etc with(nolock)  
     INNER join EmailToCandidateTxn ETXN with(nolock) on ETXN.EmailToCandidateID=etc.EmailToCandidateID  
     left outer join EmailToCandidateReadFlag ERF with(nolock) on ETXN.EmailToCandidateTxnID=ERF.EmailToCandidateTxnID  
     left outer join CandidateMaster cm with(nolock) on cm.CandidateID=ETXN.CandidateID  
     left outer join RequirementMaster rm with(nolock) on rm.RequirementID=etc.RequirementID  
     INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = etc.UserID  
     WHERE ETXN.CandidateID=@CandidateID  
     AND ((@Inhouse>0 AND 1=1)  
      OR( @Inhouse=0 AND   
      (RM.ClientID<>@InHouseClientID  
      OR ISNULL(RM.RequirementID,0)=0  
      OR (RM.RequirementID IN (  
      (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)  
        union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID  
        union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)  
      ))))   
     AND etc.CompanyID=@ComapnyID  
     AND ((@SearchString <> '""'  
     AND (contains((etc.EmailSubject, etc.EmailBody, etc.EmailTo),@SearchString)))            
     OR (@SearchString = '""' and 1=1))  
   UNION ALL  
    select etc.EmailToCandidateID  
     ,EmailTo=isnull(CM.Email,etc.EmailTo)  
     ,etc.EmailSubject  
     ,etc.EmailBody  
     ,FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate  
     ,FORMAT(etc.EmailSentDate , 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate  
     ,RM.RequirementID  
     ,rm.RequirementCode  
     ,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SentBy  
     ,CandidateID=@CandidateID   
     ,IsAttachementExist =  CASE WHEN (SELECT  
       Count(1) FROM EmailToCandidateAttachment ESAT WITH (NOLOCK)  
      WHERE ESAT.EmailToCandidateID = etc.EmailToCandidateID) > 0 THEN 1 ELSE 0 END  
     --,COUNT(1) over() as TotalCount  
    from EmailToCandidate etc with(nolock)  
    INNER join ArchiveDBData.Sourcepros.EmailToCandidateTxn ETXN with(nolock) on ETXN.EmailToCandidateID=etc.EmailToCandidateID  
    left outer join ArchiveDBData.Sourcepros.EmailToCandidateReadFlag ERF with(nolock) on ETXN.EmailToCandidateTxnID=ERF.EmailToCandidateTxnID  
    left outer join CandidateMaster cm with(nolock) on cm.CandidateID=ETXN.CandidateID  
    left outer join RequirementMaster rm with(nolock) on rm.RequirementID=etc.RequirementID  
    INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = etc.UserID  
    WHERE ETXN.CandidateID=@CandidateID  
    AND ((@Inhouse>0 AND 1=1)  
     OR( @Inhouse=0 AND   
     (RM.ClientID<>@InHouseClientID  
     OR ISNULL(RM.RequirementID,0)=0  
     OR (RM.RequirementID IN (  
     (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)  
       union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID  
       union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)  
     ))))   
    AND etc.CompanyID=@ComapnyID      
    AND ((@SearchString <> '""'  
    AND (etc.EmailSubject LIKE '%'+@SearchString+'%'  
    OR etc.EmailBody LIKE '%'+@SearchString+'%'  
    OR etc.EmailTo LIKE '%'+@SearchString+'%'))  
    OR ((@SearchString = '""')  
    AND (1 = 1)))  
    )a  
   Order by a.EmailToCandidateID desc    
   OFFSET @FirstRec Rows    
   FETCH NEXT @PageSize ROWS ONLY;    
    END  
   ELSE  
    BEGIN  
     select etc.EmailToCandidateID  
      ,EmailTo=isnull(CM.Email,etc.EmailTo)  
      ,etc.EmailSubject  
      ,etc.EmailBody  
      ,FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate  
      ,FORMAT(etc.EmailSentDate , 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate  
      ,RM.RequirementID  
      ,rm.RequirementCode  
      ,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SentBy  
      ,CandidateID=@CandidateID   
      ,IsAttachementExist =  CASE WHEN (SELECT  
        Count(1) FROM EmailToCandidateAttachment ESAT WITH (NOLOCK)  
       WHERE ESAT.EmailToCandidateID = etc.EmailToCandidateID) > 0 THEN 1 ELSE 0 END  
      ,COUNT(1) over() as TotalCount  
     from EmailToCandidate etc with(nolock)  
     INNER join EmailToCandidateTxn ETXN with(nolock) on ETXN.EmailToCandidateID=etc.EmailToCandidateID  
     left outer join EmailToCandidateReadFlag ERF with(nolock) on ETXN.EmailToCandidateTxnID=ERF.EmailToCandidateTxnID  
     left outer join CandidateMaster cm with(nolock) on cm.CandidateID=ETXN.CandidateID  
     left outer join RequirementMaster rm with(nolock) on rm.RequirementID=etc.RequirementID  
     INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = etc.UserID  
     where ETXN.CandidateID=@CandidateID  
     AND UM.RoleID= @RoleID  
     AND ((@Inhouse>0 AND 1=1)  
      OR( @Inhouse=0 AND   
      (RM.ClientID<>@InHouseClientID  
      OR ISNULL(RM.RequirementID,0)=0  
      OR (RM.RequirementID IN (  
      (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)  
        union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID  
        union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)  
      ))))   
     AND etc.CompanyID=@ComapnyID     
     AND ((@SearchString <> '""'  
     AND (contains((etc.EmailSubject, etc.EmailBody, etc.EmailTo),@SearchString)))             
     OR (@SearchString = '""' and 1=1))  
     Order by etc.EmailToCandidateID desc    
     OFFSET @FirstRec Rows    
     FETCH NEXT @PageSize ROWS ONLY;    
    END  
  END  
 ELSE  
  BEGIN  
   IF(@IsRangamCares=0)  
    BEGIN  
     IF(@IsArchived=1)  
      BEGIN  
       Select *,COUNT(1) OVER () AS TotalCount from   
        (  
         select etc.EmailToCandidateID  
          ,EmailTo=isnull(CM.Email,etc.EmailTo)  
          ,etc.EmailSubject  
          ,etc.EmailBody  
          ,FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate  
          ,FORMAT(etc.EmailSentDate , 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate  
          ,RM.RequirementID     
          ,rm.RequirementCode  
          ,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SentBy  
          ,CandidateID=@CandidateID   
          ,IsAttachementExist =  CASE WHEN (SELECT  
            Count(1) FROM EmailToCandidateAttachment ESAT WITH (NOLOCK)  
           WHERE ESAT.EmailToCandidateID = etc.EmailToCandidateID) > 0 THEN 1 ELSE 0 END  
          --,COUNT(1) over() as TotalCount  
         from EmailToCandidate etc with(nolock)  
         INNER join EmailToCandidateTxn ETXN with(nolock) on ETXN.EmailToCandidateID=etc.EmailToCandidateID  
         left outer join EmailToCandidateReadFlag ERF with(nolock) on ETXN.EmailToCandidateTxnID=ERF.EmailToCandidateTxnID  
         left outer join CandidateMaster cm with(nolock) on cm.CandidateID=ETXN.CandidateID  
         left outer join RequirementMaster rm with(nolock) on rm.RequirementID=etc.RequirementID  
         INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = etc.UserID  
         WHERE  
         ETXN.CandidateID=@CandidateID  
         AND UM.RoleID <> 23  
         AND etc.CompanyID=@ComapnyID  
         AND ((@Inhouse>0 AND 1=1)  
          OR( @Inhouse=0 AND   
          (RM.ClientID<>@InHouseClientID  
          OR ISNULL(RM.RequirementID,0)=0  
          OR (RM.RequirementID IN (  
          (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)  
            union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID  
            union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)  
          ))))  
         AND ((@SearchString <> '""'  
         AND (contains((etc.EmailSubject, etc.EmailBody, etc.EmailTo),@SearchString)))             
         OR (@SearchString = '""' and 1=1))  
       UNION ALL  
        select etc.EmailToCandidateID  
         ,EmailTo=isnull(CM.Email,etc.EmailTo)  
         ,etc.EmailSubject  
         ,etc.EmailBody  
         ,FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate  
         ,FORMAT(etc.EmailSentDate , 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate  
         ,RM.RequirementID  
         ,rm.RequirementCode  
         ,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SentBy  
         ,CandidateID=@CandidateID   
         ,IsAttachementExist =  CASE WHEN (SELECT  
           Count(1) FROM EmailToCandidateAttachment ESAT WITH (NOLOCK)  
          WHERE ESAT.EmailToCandidateID = etc.EmailToCandidateID) > 0 THEN 1 ELSE 0 END  
         --,COUNT(1) over() as TotalCount  
        from ArchiveDBData.Sourcepros.EmailToCandidate etc with(nolock)  
        INNER join ArchiveDBData.Sourcepros.EmailToCandidateTxn ETXN with(nolock) on ETXN.EmailToCandidateID=etc.EmailToCandidateID  
        left outer join ArchiveDBData.Sourcepros.EmailToCandidateReadFlag ERF with(nolock) on ETXN.EmailToCandidateTxnID=ERF.EmailToCandidateTxnID  
        left outer join CandidateMaster cm with(nolock) on cm.CandidateID=ETXN.CandidateID  
        left outer join RequirementMaster rm with(nolock) on rm.RequirementID=etc.RequirementID  
        INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = etc.UserID  
        WHERE ETXN.CandidateID=@CandidateID  
        AND UM.RoleID <> 23  
        AND ((@Inhouse>0 AND 1=1)  
         OR( @Inhouse=0 AND   
         (RM.ClientID<>@InHouseClientID  
         OR ISNULL(RM.RequirementID,0)=0  
         OR (RM.RequirementID IN (  
         (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)  
           union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID  
           union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)  
         ))))  
        AND etc.CompanyID=@ComapnyID  
        AND ((@SearchString <> '""'  
        AND (etc.EmailSubject LIKE '%'+@SearchString+'%'  
        OR etc.EmailBody LIKE '%'+@SearchString+'%'  
        OR etc.EmailTo LIKE '%'+@SearchString+'%'))  
        OR ((@SearchString = '""')  
        AND (1 = 1)))  
        )a  
       Order by a.EmailToCandidateID desc    
       OFFSET @FirstRec Rows    
       FETCH NEXT @PageSize ROWS ONLY;    
      END  
     ELSE  
      BEGIN  
       select etc.EmailToCandidateID  
        ,EmailTo=isnull(CM.Email,etc.EmailTo)  
        ,etc.EmailSubject  
        ,etc.EmailBody  
        ,FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate  
        ,FORMAT(etc.EmailSentDate , 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate  
        ,RM.RequirementID  
        ,rm.RequirementCode  
        ,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SentBy  
        ,CandidateID=@CandidateID   
        ,IsAttachementExist =  CASE WHEN (SELECT  
          Count(1) FROM EmailToCandidateAttachment ESAT WITH (NOLOCK)  
         WHERE ESAT.EmailToCandidateID = etc.EmailToCandidateID) > 0 THEN 1 ELSE 0 END  
        ,COUNT(1) over() as TotalCount  
       from EmailToCandidate etc with(nolock)  
       INNER join EmailToCandidateTxn ETXN with(nolock) on ETXN.EmailToCandidateID=etc.EmailToCandidateID  
       left outer join EmailToCandidateReadFlag ERF with(nolock) on ETXN.EmailToCandidateTxnID=ERF.EmailToCandidateTxnID  
       left outer join CandidateMaster cm with(nolock) on cm.CandidateID=ETXN.CandidateID  
       left outer join RequirementMaster rm with(nolock) on rm.RequirementID=etc.RequirementID  
       INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = etc.UserID  
       where ETXN.CandidateID=@CandidateID  
       AND UM.RoleID <> 23  
       AND ((@Inhouse>0 AND 1=1)  
        OR( @Inhouse=0 AND   
        (RM.ClientID<>@InHouseClientID  
        OR ISNULL(RM.RequirementID,0)=0  
        OR (RM.RequirementID IN (  
        (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)  
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID  
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)  
        ))))  
       AND etc.CompanyID=@ComapnyID  
       AND ((@SearchString <> '""'  
       AND (contains((etc.EmailSubject, etc.EmailBody, etc.EmailTo),@SearchString)))             
       OR (@SearchString = '""' and 1=1))     
       Order by etc.EmailToCandidateID desc    
       OFFSET @FirstRec Rows    
       FETCH NEXT @PageSize ROWS ONLY;    
      END  
    END    
   ELSE  
    BEGIN  
     IF(@IsArchived=1)  
      BEGIN  
       Select *,COUNT(1) OVER () AS TotalCount from (select etc.EmailToCandidateID  
        ,EmailTo=isnull(CM.Email,etc.EmailTo)  
        ,etc.EmailSubject  
        ,etc.EmailBody  
        ,FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate  
        ,FORMAT(etc.EmailSentDate , 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate  
        ,RM.RequirementID  
        ,rm.RequirementCode  
        ,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SentBy  
        ,CandidateID=@CandidateID   
        ,IsAttachementExist =  CASE WHEN (SELECT  
          Count(1) FROM EmailToCandidateAttachment ESAT WITH (NOLOCK)  
         WHERE ESAT.EmailToCandidateID = etc.EmailToCandidateID) > 0 THEN 1 ELSE 0 END  
        --,COUNT(1) over() as TotalCount  
       from EmailToCandidate etc with(nolock)  
       INNER join EmailToCandidateTxn ETXN with(nolock) on ETXN.EmailToCandidateID=etc.EmailToCandidateID  
       left outer join EmailToCandidateReadFlag ERF with(nolock) on ETXN.EmailToCandidateTxnID=ERF.EmailToCandidateTxnID  
       left outer join CandidateMaster cm with(nolock) on cm.CandidateID=ETXN.CandidateID  
       left outer join RequirementMaster rm with(nolock) on rm.RequirementID=etc.RequirementID  
       INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = etc.UserID  
       WHERE ETXN.CandidateID=@CandidateID     
       AND ((@Inhouse>0 AND 1=1)  
        OR( @Inhouse=0 AND   
        (RM.ClientID<>@InHouseClientID  
        OR ISNULL(RM.RequirementID,0)=0  
        OR (RM.RequirementID IN (  
        (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)  
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID  
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)  
        ))))  
       AND etc.CompanyID=@ComapnyID  
       AND ((@SearchString <> '""'  
       AND (contains((etc.EmailSubject, etc.EmailBody, etc.EmailTo),@SearchString)))             
       OR (@SearchString = '""' and 1=1))  
      UNION ALL  
       select etc.EmailToCandidateID  
        ,EmailTo=isnull(CM.Email,etc.EmailTo)  
        ,etc.EmailSubject  
        ,etc.EmailBody  
        ,FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate  
        ,FORMAT(etc.EmailSentDate , 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate  
        ,RM.RequirementID  
        ,rm.RequirementCode  
        ,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SentBy  
        ,CandidateID=@CandidateID   
        ,IsAttachementExist =  CASE WHEN (SELECT  
        Count(1) FROM EmailToCandidateAttachment ESAT WITH (NOLOCK)  
       WHERE ESAT.EmailToCandidateID = etc.EmailToCandidateID) > 0 THEN 1 ELSE 0 END  
       from ArchiveDBData.Sourcepros.EmailToCandidate etc with(nolock)  
       INNER join ArchiveDBData.Sourcepros.EmailToCandidateTxn ETXN with(nolock) on ETXN.EmailToCandidateID=etc.EmailToCandidateID  
       left outer join ArchiveDBData.Sourcepros.EmailToCandidateReadFlag ERF with(nolock) on ETXN.EmailToCandidateTxnID=ERF.EmailToCandidateTxnID  
       left outer join CandidateMaster cm with(nolock) on cm.CandidateID=ETXN.CandidateID  
       left outer join RequirementMaster rm with(nolock) on rm.RequirementID=etc.RequirementID  
       INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = etc.UserID  
       WHERE ETXN.CandidateID=@CandidateID  
       AND ((@Inhouse>0 AND 1=1)  
        OR( @Inhouse=0 AND   
        (RM.ClientID<>@InHouseClientID  
        OR ISNULL(RM.RequirementID,0)=0  
        OR (RM.RequirementID IN (  
        (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)  
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID  
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)  
        ))))  
       AND etc.CompanyID=@ComapnyID  
       AND ((@SearchString <> '""'  
       AND (etc.EmailSubject LIKE '%'+@SearchString+'%'  
       OR etc.EmailBody LIKE '%'+@SearchString+'%'  
       OR etc.EmailTo LIKE '%'+@SearchString+'%'))  
       OR ((@SearchString = '""')  
       AND (1 = 1)))  
       )a  
      Order by a.EmailToCandidateID desc    
      OFFSET @FirstRec Rows    
      FETCH NEXT @PageSize ROWS ONLY;    
      END  
     ELSE  
      BEGIN  
       select etc.EmailToCandidateID  
        ,EmailTo=isnull(CM.Email,etc.EmailTo)  
        ,etc.EmailSubject  
        ,etc.EmailBody  
        ,FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate  
        ,FORMAT(etc.EmailSentDate , 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate  
        ,RM.RequirementID  
        ,rm.RequirementCode  
        ,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SentBy  
        ,CandidateID=@CandidateID   
        ,IsAttachementExist =  CASE WHEN (SELECT  
          Count(1) FROM EmailToCandidateAttachment ESAT WITH (NOLOCK)  
         WHERE ESAT.EmailToCandidateID = etc.EmailToCandidateID) > 0 THEN 1 ELSE 0 END  
        ,COUNT(1) over() as TotalCount  
       from EmailToCandidate etc with(nolock)  
       INNER join EmailToCandidateTxn ETXN with(nolock) on ETXN.EmailToCandidateID=etc.EmailToCandidateID  
       left outer join EmailToCandidateReadFlag ERF with(nolock) on ETXN.EmailToCandidateTxnID=ERF.EmailToCandidateTxnID  
       left outer join CandidateMaster cm with(nolock) on cm.CandidateID=ETXN.CandidateID  
       left outer join RequirementMaster rm with(nolock) on rm.RequirementID=etc.RequirementID  
       INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = etc.UserID  
       where ETXN.CandidateID=@CandidateID  
       AND ((@Inhouse>0 AND 1=1)  
        OR( @Inhouse=0 AND   
        (RM.ClientID<>@InHouseClientID  
        OR ISNULL(RM.RequirementID,0)=0  
        OR (RM.RequirementID IN (  
        (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)  
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID  
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)  
        ))))  
       AND etc.CompanyID=@ComapnyID  
       AND ((@SearchString <> '""'  
       AND (contains((etc.EmailSubject, etc.EmailBody, etc.EmailTo),@SearchString)))             
       OR (@SearchString = '""' and 1=1))  
      Order by etc.EmailToCandidateID desc    
      OFFSET @FirstRec Rows    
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

