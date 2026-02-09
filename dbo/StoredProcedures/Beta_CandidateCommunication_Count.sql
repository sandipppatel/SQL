  
CREATE PROCEDURE [dbo].[Beta_CandidateCommunication_Count]              
              
/*              
 Author  : Sweta Rana              
 Created date: 28-11-2018              
 Description : Candidate Communication Count              
  Parameters : EXEC [dbo].[Beta_CandidateCommunication_Count]               
      @CandidateID =902535,              
      @CompanyId=1,              
      @IsRangamCares=1,              
      @RoleID=1,              
      @IsArchieve=1              
              
Update History :-              
------------------------------------------------------------------------------------------------              
SrNo.                        UpdatedDate                  UpdatedBy                     Description              
1.                           31-Oct-2024      Shailesh Desai                CAB ID - 10870              
2.         17-Jan-2025      Brijesh Dixit           CAB 11220             
3.         17-Jan-2025    Brijesh Dixit         CAB 11220 - enhancement        
4.         29-oct-2025    Shilpa Kulkarni     CAB 12263 - Changed Inner Join to left  for correct @SMSCount logic  
5.         06-Nov-2025    Sunil Jadhav        Added @CandidateID in the where codition to fix the count on line Number 176  
*/              
              
              
(@IsRangamCares BIT = 0,              
@CandidateID   INT = NULL,              
@CompanyID     TINYINT = 0              
,@RoleID int              
,@IsArchieve bit=0              
,@UserID INT=0              
,@isRedeploymentCallAccess BIT = 0              
 )              
AS              
 BEGIN              
 BEGIN TRY              
  DECLARE @Inhouse INT =0              
  DECLARE @InHouseClientID INT=110              
                
  SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)               
  INNER JOIN UserPermission UM WITH(NOLOCK)              
   ON UM.PermissionID=P.PermissionID               
  WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@UserID            
        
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
            
            
  DECLARE @ExcludeFolderIds TABLE (ID INT);            
              
  -- Set folder exclusion based on logic            
  DECLARE @ExcludeFolderIdsList VARCHAR(MAX);            
  IF @IsRangamCares = 0 AND @RoleID != 23            
   INSERT INTO @ExcludeFolderIds(ID)            
   VALUES (21), (52);            
  ELSE            
   INSERT INTO @ExcludeFolderIds(ID)            
   VALUES (21);            
            
  -- Calculate InboxCount dynamically            
  DECLARE @InboxCount INT            
   ,@Outboxcount INT            
   ,@PhoneCount INT            
   ,@SMSCount INT;            
  -- Primary DB Count          
        
  SELECT @InboxCount = COUNT(1)            
  FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)            
  INNER JOIN EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK)         
   ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID        
  LEFT JOIN EmailReceiveFromSvcRequirement rvcReq WITH (NOLOCK)         
   ON rvcReq.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID              
  LEFT JOIN RequirementMaster RM WITH(NOLOCK)              
   ON RM.RequirementID=rvcReq.RequirementID             
  WHERE rvcCan.CandidateID = @CandidateID          
  AND rvc.CompanyID = @CompanyID        
  AND ((@Inhouse>0 AND 1=1)              
             OR( @Inhouse=0 AND               
             (RM.ClientID<>@InHouseClientID              
             OR ISNULL(RM.RequirementID,0)=0              
             OR (RM.RequirementID IN (              
             (SELECT RequirementID FROM RequirementAssignTxn a WITH(NOLOCK) WHERE a.RequirementID = RM.RequirementID         
    AND  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)              
               UNION SELECT RequirementID FROM RequirementUserTxn a WITH(NOLOCK)         
    WHERE a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID              
               UNION SELECT RequirementID FROM RequirementUserTxn a WITH(NOLOCK)         
    WHERE a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)              
             ))))           
  AND rvc.EmailFolderID NOT IN (            
  SELECT ID FROM @ExcludeFolderIds)            
  AND (              
  (@PermissionID = 0 AND NOT EXISTS (              
  SELECT 1               
  FROM CandidateRangamworksTxn cr WITH (NOLOCK)              
  WHERE cr.CompanyID = rvc.CompanyID AND   Cr.CandidateID=rvcCan.CandidateID            
  ))              
  OR              
  (@PermissionID > 0 AND EXISTS (              
  SELECT 1               
  FROM CandidateRangamworksTxn cr WITH (NOLOCK)              
  WHERE cr.CompanyID = rvc.CompanyID AND   Cr.CandidateID=rvcCan.CandidateID            
  ))              
  );         
          
  SELECT @Outboxcount=COUNT(1)            
  FROM EmailToCandidate etc WITH (NOLOCK)            
  LEFT JOIN EmailToCandidateTxn ETXN1 WITH (NOLOCK)         
   ON ETXN1.EmailToCandidateID = etc.EmailToCandidateID            
  LEFT JOIN UserMaster UM WITH (NOLOCK)         
   ON UM.UserID = etc.UserID            
  LEFT JOIN RequirementMaster RM WITH(NOLOCK)        
   ON RM.RequirementID=ETC.RequirementID        
  WHERE ETXN1.CandidateID = @CandidateID           
        AND etc.CompanyID = @CompanyID        
  AND ((@Inhouse>0 AND 1=1)              
             OR( @Inhouse=0 AND               
             (RM.ClientID<>@InHouseClientID              
             OR ISNULL(RM.RequirementID,0)=0              
             OR (RM.RequirementID IN (              
             (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)              
               union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID              
               union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)              
             ))))        
        AND (            
        (@IsUserRole23 = 1 AND UM.RoleID = 23) OR            
        (@IsUserRole23 = 0 AND @IsNotRangamCares = 1 AND UM.RoleID <> 23) OR            
        (@IsUserRole23 = 0 AND @IsNotRangamCares = 0)            
         )            
      AND (              
      (@PermissionID = 0 AND NOT EXISTS (              
       SELECT 1               
       FROM CandidateRangamworksTxn cr WITH (NOLOCK)              
       WHERE cr.CandidateID = ETXN1.CandidateID              
         AND cr.CompanyID = ETXN1.CompanyID              
      ))              
      OR              
      (@PermissionID > 0 AND EXISTS (              
       SELECT 1               
       FROM CandidateRangamworksTxn cr WITH (NOLOCK)              
       WHERE cr.CandidateID = ETXN1.CandidateID              
         AND cr.CompanyID = ETXN1.CompanyID              
      ))              
      )          
           
 -- Archive DB Count (if IsArchive = 1)            
  IF @IsArchieve = 1            
  BEGIN            
   SELECT @InboxCount = @InboxCount + COUNT(1)            
   FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster rvc WITH (NOLOCK)         
   INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK)         
    ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID        
    WHERE rvcCan.CandidateID = @CandidateID            
      AND rvc.CompanyID = @CompanyID            
      AND rvc.EmailFolderID NOT IN (            
     SELECT ID FROM @ExcludeFolderIds)            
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
            
   SELECT @Outboxcount = @Outboxcount + COUNT(1)           
   FROM ArchiveDBData.Sourcepros.EmailToCandidate etc WITH (NOLOCK)            
   LEFT JOIN ArchiveDBData.Sourcepros.EmailToCandidateTxn ETXN1 WITH (NOLOCK)         
    ON ETXN1.EmailToCandidateID = etc.EmailToCandidateID            
   LEFT JOIN UserMaster UM WITH (NOLOCK)         
    ON UM.UserID = etc.UserID            
   LEFT JOIN RequirementMaster RM WITH(NOLOCK)        
    ON RM.RequirementID=ETC.RequirementID        
   WHERE ETXN1.CandidateID = @CandidateID            
    AND etc.CompanyID = @CompanyID            
    AND ((@Inhouse>0 AND 1=1)              
     OR( @Inhouse=0 AND               
     (RM.ClientID<>@InHouseClientID              
     OR ISNULL(RM.RequirementID,0)=0              
     OR (RM.RequirementID IN (              
     (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)              
       union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID              
       union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)              
     ))))        
    AND (            
      (@IsUserRole23 = 1 AND UM.RoleID = 23) OR            
      (@IsUserRole23 = 0 AND @IsNotRangamCares = 1 AND UM.RoleID <> 23) OR            
      (@IsUserRole23 = 0 AND @IsNotRangamCares = 0)            
    )            
     AND (              
    (@PermissionID = 0 AND NOT EXISTS (              
     SELECT 1               
     FROM CandidateRangamworksTxn cr WITH (NOLOCK)              
     WHERE cr.CandidateID = ETXN1.CandidateID              
    AND cr.CompanyID = ETXN1.CompanyID              
    ))              
    OR              
    (@PermissionID > 0 AND EXISTS (              
     SELECT 1               
     FROM CandidateRangamworksTxn cr WITH (NOLOCK)              
     WHERE cr.CandidateID = ETXN1.CandidateID              
    AND cr.CompanyID = ETXN1.CompanyID              
    ))              
    )                    
  END         
        
             
          SELECT @PhoneCount =COUNT(1)              
          FROM CallConversation cc WITH (NOLOCK)              
            INNER JOIN CandidateCallConversationTxn ccTxn WITH (NOLOCK) ON ccTxn.CallConversationID = cc.CallConversationID              
            INNER JOIN UserMaster UM1 WITH (NOLOCK) ON ccTxn.UserID = UM1.UserID              
            LEFT JOIN RequirementMaster RM WITH(NOLOCK)              
             ON RM.RequirementID=ccTxn.RequirementID              
          WHERE ccTxn.CandidateID = @CandidateID              
             AND ccTxn.CompanyID = @CompanyID              
              AND (            
        (@IsUserRole23 = 1 AND UM1.RoleID = 23) OR            
        (@IsUserRole23 = 0 AND @IsNotRangamCares = 1 AND UM1.RoleID <> 23) OR            
        (@IsUserRole23 = 0 AND @IsNotRangamCares = 0)            
         )         
   AND ((@Inhouse>0 AND 1=1)              
             OR( @Inhouse=0 AND               
             (RM.ClientID<>@InHouseClientID              
             OR ISNULL(RM.RequirementID,0)=0              
             OR (RM.RequirementID IN (              
             (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)              
               union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID              
               union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)              
             ))))              
             AND ((@isRedeploymentCallAccess = 1 AND 1 = 1) OR (@isRedeploymentCallAccess = 0 AND CC.TemplateID <> @RedeploymentCallTemplateID))        
  AND (              
      (@PermissionID = 0 AND NOT EXISTS (              
       SELECT 1               
       FROM CandidateRangamworksTxn cr WITH (NOLOCK)              
       WHERE cr.CandidateID = ccTxn.CandidateID              
         AND cr.CompanyID = ccTxn.CompanyID              
      ))              
      OR              
      (@PermissionID > 0 AND EXISTS (              
       SELECT 1               
       FROM CandidateRangamworksTxn cr WITH (NOLOCK)              
       WHERE cr.CandidateID = ccTxn.CandidateID              
         AND cr.CompanyID = ccTxn.CompanyID              
      ))              
      )          
                 
   SELECT @SMSCount=COUNT(1)              
          FROM SMSMaster SMS WITH (NOLOCK)              
            LEFT JOIN UserMaster um WITH (NOLOCK) ON um.UserID = SMS.UserID              
            LEFT JOIN RequirementMaster RM WITH(NOLOCK)              
             ON RM.RequirementID=SMS.RequirementID              
          WHERE SMS.CandidateID = @CandidateID              
             AND SMS.CompanyID = @CompanyID              
             AND (            
   (@IsUserRole23 = 1 AND um.RoleID = 23) OR            
   (@IsUserRole23 = 0 AND @IsNotRangamCares = 1 AND um.RoleID <> 23) OR            
   (@IsUserRole23 = 0 AND @IsNotRangamCares = 0)            
    )         
   AND ((@Inhouse>0 AND 1=1)              
             OR( @Inhouse=0 AND               
             (RM.ClientID<>@InHouseClientID              
             OR ISNULL(RM.RequirementID,0)=0              
             OR (RM.RequirementID IN (              
             (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)              
               union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID              
               union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)              
             ))))          
   AND (              
      (@PermissionID = 0 AND NOT EXISTS (              
       SELECT 1               
       FROM CandidateRangamworksTxn cr WITH (NOLOCK)              
       WHERE cr.CandidateID = sms.CandidateID              
         AND cr.CompanyID = sms.CompanyID              
      ))              
      OR              
      (@PermissionID > 0 AND EXISTS (              
       SELECT 1               
       FROM CandidateRangamworksTxn cr WITH (NOLOCK)              
       WHERE cr.CandidateID = sms.CandidateID              
         AND cr.CompanyID = sms.CompanyID              
      ))              
      )          
        
SELECT cm.CandidateID,              
        CM.CandidateName,              
        cm.Email,              
        cm.MainAddress,              
        cm.ZIPCode,              
        Flags.UnSubscribed,              
        Flags.DNC,              
        CandidateFlagStatus=CF.candidateID,            
  Flags.UnSubscribedSMS,              
        Inboxcount =@InboxCount,              
        OutBoxCount =@Outboxcount,              
  PhoneCount =@PhoneCount,              
  SMSCount =@SMSCount              
                   
        FROM Beta_vw_Candidate_All_Detail cm WITH (NOLOCK)              
          LEFT JOIN Beta_vw_Candidate_Flags Flags WITH (NOLOCK) ON Flags.CandidateID = cm.CandidateID              
          LEFT JOIN Beta_vw_FlagCandidateList CF WITH (NOLOCK)              
            ON CF.CandidateID = cm.CandidateID              
        WHERE cm.CandidateID = @CandidateID              
           AND CM.CompanyID = @CompanyID;              
                  
                   
               
         END TRY              
         BEGIN CATCH              
             EXEC uspErrorHandling;              
         END CATCH;              
     END

GO

