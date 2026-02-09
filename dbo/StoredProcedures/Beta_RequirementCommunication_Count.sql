CREATE PROCEDURE [dbo].[Beta_RequirementCommunication_Count]  
/*  
    Author       : Sweta Rana  
    Created date : 28-11-2018  
    Description  : Requirement Communication Count  
    Parameters   :   
        EXEC [dbo].[Beta_RequirementCommunication_Count]   
            @IsRangamCares=0,  
            @RequirementID =129855,  
            @CompanyId=1,  
            @RoleID=1,  
            @IsArchive=0,  
            @isRedeploymentCallAccess=0,  
            @UserID=1081  
    Update History :-  
    -----------------------------------------------------------------------------------------  
    SrNo. | UpdatedDate | UpdatedBy      | Description  
    -----------------------------------------------------------------------------------------  
    1     | 31-Oct-2024 | Shailesh Desai | CAB ID - 10870  
    2     | 03-Sep-2025 | Haresh Kyada   | RangamWorks Group policy apply for role and update whole count login for email inbox, outbox, phone call, and SMS
	3     | 31-Oct-2025 | Aravindhan     | Changes on Usermaster join for SMS count to synch with SMS lising sp
    -----------------------------------------------------------------------------------------  
*/  
(  
    @IsRangamCares BIT = 0,  
    @RequirementID INT = NULL,  
    @CompanyID TINYINT = 0,  
    @RoleID INT = 0,  
    @IsArchive INT = 0,  
    @isRedeploymentCallAccess BIT = 0,  
    @UserID INT = NULL  
)  
AS  
BEGIN  
    BEGIN TRY  
        DECLARE @RedeploymentCallTemplateID INT;  
        SELECT @RedeploymentCallTemplateID = KEYValue   
        FROM AppConfig   
        WHERE KeyText = 'CallConversation.RedeploymentCalls.TemplateID';  
  
        DECLARE @PermissionID INT, @CheckPermissionID INT = 0;  
        SELECT @CheckPermissionID = KeyValue   
        FROM AppConfig WITH (NOLOCK)  
        WHERE KeyText = 'RangamWorks-Groups';  
  
        SELECT @PermissionID = PermissionID   
        FROM UserPermission WITH (NOLOCK)  
        WHERE UserID = @UserID   
        AND PermissionID = @CheckPermissionID;  
  
        SET @PermissionID = ISNULL(@PermissionID, 0);  
  
        DECLARE @IsUserRole23 BIT = CASE WHEN @RoleID = 23 THEN 1 ELSE 0 END;  
        DECLARE @IsNotRangamCares BIT = CASE WHEN @IsRangamCares = 0 THEN 1 ELSE 0 END;  
  
        DECLARE @ExcludeFolderIds TABLE (ID INT);  
  
        IF @IsRangamCares = 0 AND @RoleID != 23  
            INSERT INTO @ExcludeFolderIds(ID) VALUES (21), (52);  
        ELSE  
            INSERT INTO @ExcludeFolderIds(ID) VALUES (21);  
  
        DECLARE   
            @InboxCount INT,  
            @Outboxcount INT,  
            @PhoneCount INT,  
            @SMSCount INT;  
  
        -- Inbox count - Main DB  
        SELECT @InboxCount = COUNT(1)  
        FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)  
        INNER JOIN EmailReceiveFromSvcRequirement rvcRe WITH (NOLOCK)  
            ON rvcRe.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
        WHERE rvcRe.RequirementID = @RequirementID  
            AND rvc.CompanyID = @CompanyID  
            AND rvc.EmailFolderID NOT IN (SELECT ID FROM @ExcludeFolderIds)  
            AND (  
                (@PermissionID = 0 AND NOT EXISTS (  
                    SELECT 1   
                    FROM CandidateRangamworksTxn cr WITH (NOLOCK)  
                    INNER JOIN EmailReceiveFromSvcCandidate CC WITH (NOLOCK)  
                        ON CC.CandidateID = CR.CandidateID  
                    WHERE cr.CompanyID = rvc.CompanyID  
                        AND CC.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
                ))  
                OR  
                (@PermissionID > 0 AND EXISTS (  
                    SELECT 1   
                    FROM CandidateRangamworksTxn cr WITH (NOLOCK)  
                    INNER JOIN EmailReceiveFromSvcCandidate CC WITH (NOLOCK)  
                        ON CC.CandidateID = CR.CandidateID  
                    WHERE cr.CompanyID = rvc.CompanyID  
                        AND CC.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
                ))  
            );  
  
        -- Outbox count - Main DB  
        SELECT @Outboxcount = COUNT(1)  
        FROM EmailToCandidate etc WITH (NOLOCK)  
     LEFT JOIN EmailToCandidateTxn ETXN1 WITH (NOLOCK)   
            ON ETXN1.EmailToCandidateID = etc.EmailToCandidateID  
        LEFT JOIN UserMaster UM WITH (NOLOCK)   
            ON UM.UserID = etc.UserID  
        WHERE etc.RequirementID = @RequirementID  
            AND etc.CompanyID = @CompanyID  
            AND (  
                (@IsUserRole23 = 1 AND UM.RoleID = 23)  
                OR (@IsUserRole23 = 0 AND @IsNotRangamCares = 1 AND UM.RoleID <> 23)  
                OR (@IsUserRole23 = 0 AND @IsNotRangamCares = 0)  
            )  
            AND (  
                (@PermissionID = 0 AND (  
                    (ETXN1.CandidateID IS NULL AND NOT EXISTS (  
                        SELECT 1 FROM UserPermission UP WITH (NOLOCK)  
                        WHERE UP.UserID = etc.UserID  
                            AND UP.PermissionID = @CheckPermissionID  
                    ))  
                    OR  
                    (ETXN1.CandidateID IS NOT NULL AND NOT EXISTS (  
                        SELECT 1 FROM CandidateRangamworksTxn cr WITH (NOLOCK)  
                        WHERE cr.CompanyID = ETXN1.CompanyID  
                            AND cr.CandidateID = ETXN1.CandidateID  
                    ))  
                ))  
                OR  
                (@PermissionID > 0 AND (  
                    (ETXN1.CandidateID IS NULL AND EXISTS (  
                        SELECT 1 FROM UserPermission UP WITH (NOLOCK)  
                        WHERE UP.UserID = etc.UserID  
                            AND UP.PermissionID = @CheckPermissionID  
                    ))  
                    OR  
                    (ETXN1.CandidateID IS NOT NULL AND EXISTS (  
                        SELECT 1 FROM CandidateRangamworksTxn cr WITH (NOLOCK)  
                        WHERE cr.CompanyID = ETXN1.CompanyID  
                            AND cr.CandidateID = ETXN1.CandidateID  
                    ))  
                ))  
            );  
  
        -- Inbox/Outbox from Archive DB if applicable  
        IF @IsArchive = 1  
        BEGIN  
            -- Archive Inbox  
            SELECT @InboxCount = @InboxCount + COUNT(1)  
            FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster rvc WITH (NOLOCK)  
            INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement rvcRe WITH (NOLOCK)  
                ON rvcRe.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
            WHERE rvcRe.RequirementID = @RequirementID  
                AND rvc.CompanyID = @CompanyID  
                AND rvc.EmailFolderID NOT IN (SELECT ID FROM @ExcludeFolderIds)  
                AND (  
                    (@PermissionID = 0 AND NOT EXISTS (  
                        SELECT 1   
                        FROM CandidateRangamworksTxn cr WITH (NOLOCK)  
                        INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcCandidate CC WITH (NOLOCK)  
                            ON CC.CandidateID = CR.CandidateID  
                        WHERE cr.CompanyID = rvc.CompanyID  
                            AND CC.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
                    ))  
                    OR  
                    (@PermissionID > 0 AND EXISTS (  
                        SELECT 1   
                        FROM CandidateRangamworksTxn cr WITH (NOLOCK)  
                        INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcCandidate CC WITH (NOLOCK)  
                            ON CC.CandidateID = CR.CandidateID  
                        WHERE cr.CompanyID = rvc.CompanyID  
                            AND CC.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
                    ))  
                );  
  
            -- Archive Outbox  
            SELECT @Outboxcount = @Outboxcount + COUNT(1)  
            FROM ArchiveDBData.Sourcepros.EmailToCandidate etc WITH (NOLOCK)  
            LEFT JOIN ArchiveDBData.Sourcepros.EmailToCandidateTxn ETXN1 WITH (NOLOCK)   
                ON ETXN1.EmailToCandidateID = etc.EmailToCandidateID  
            LEFT JOIN UserMaster UM WITH (NOLOCK)   
                ON UM.UserID = etc.UserID  
            WHERE etc.RequirementID = @RequirementID  
                AND etc.CompanyID = @CompanyID  
                AND (  
                    (@IsUserRole23 = 1 AND UM.RoleID = 23)  
                    OR (@IsUserRole23 = 0 AND @IsNotRangamCares = 1 AND UM.RoleID <> 23)  
                    OR (@IsUserRole23 = 0 AND @IsNotRangamCares = 0)  
                )  
                AND (  
                    (@PermissionID = 0 AND (  
                        (ETXN1.CandidateID IS NULL AND NOT EXISTS (  
                            SELECT 1 FROM UserPermission UP WITH (NOLOCK)  
                            WHERE UP.UserID = etc.UserID  
                                AND UP.PermissionID = @CheckPermissionID  
                        ))  
                        OR  
                        (ETXN1.CandidateID IS NOT NULL AND NOT EXISTS (  
                            SELECT 1 FROM CandidateRangamworksTxn cr WITH (NOLOCK)  
                            WHERE cr.CompanyID = ETXN1.CompanyID  
                                AND cr.CandidateID = ETXN1.CandidateID  
                        ))  
                    ))  
                    OR  
                    (@PermissionID > 0 AND (  
                        (ETXN1.CandidateID IS NULL AND EXISTS (  
                            SELECT 1 FROM UserPermission UP WITH (NOLOCK)  
                            WHERE UP.UserID = etc.UserID  
                                AND UP.PermissionID = @CheckPermissionID  
                        ))  
                        OR  
                        (ETXN1.CandidateID IS NOT NULL AND EXISTS (  
                            SELECT 1 FROM CandidateRangamworksTxn cr WITH (NOLOCK)  
                            WHERE cr.CompanyID = ETXN1.CompanyID  
                                AND cr.CandidateID = ETXN1.CandidateID  
                        ))  
                    ))  
                );  
        END  
  
        -- Phone call count  
        SELECT @PhoneCount = COUNT(1)  
        FROM CallConversation cc WITH (NOLOCK)  
        INNER JOIN CandidateCallConversationTxn ccTxn WITH (NOLOCK)  
            ON ccTxn.CallConversationID = cc.CallConversationID  
        LEFT JOIN UserMaster um WITH (NOLOCK)  
            ON um.UserID = ccTxn.UserID  
        WHERE ccTxn.RequirementID = @RequirementID  
            AND ccTxn.CompanyID = @CompanyID  
            AND (  
                (@IsUserRole23 = 1 AND um.RoleID = 23)  
                OR (@IsUserRole23 = 0 AND @IsNotRangamCares = 1 AND um.RoleID <> 23)  
                OR (@IsUserRole23 = 0 AND @IsNotRangamCares = 0)  
            )  
            AND (  
                @isRedeploymentCallAccess = 1  
                OR cc.TemplateID <> @RedeploymentCallTemplateID  
            )  
            AND (  
                (@PermissionID = 0 AND NOT EXISTS (  
                    SELECT 1 FROM CandidateRangamworksTxn cr WITH (NOLOCK)  
                    WHERE cr.CandidateID = ccTxn.CandidateID  
                        AND cr.CompanyID = ccTxn.CompanyID  
                ))  
                OR  
                (@PermissionID > 0 AND EXISTS (  
                    SELECT 1 FROM CandidateRangamworksTxn cr WITH (NOLOCK)  
                    WHERE cr.CandidateID = ccTxn.CandidateID  
                        AND cr.CompanyID = ccTxn.CompanyID  
                ))  
            );  
  
        -- SMS count  
        SELECT @SMSCount = COUNT(1)  
        FROM SMSMaster sms WITH (NOLOCK)  
        INNER JOIN UserMaster um WITH (NOLOCK)  
            ON um.UserID = sms.UserID  
        WHERE sms.RequirementID = @RequirementID  
            AND sms.CompanyID = @CompanyID  
            AND (  
                (@IsUserRole23 = 1 AND um.RoleID = 23)  
                OR (@IsUserRole23 = 0 AND @IsNotRangamCares = 1 AND um.RoleID <> 23)  
                OR (@IsUserRole23 = 0 AND @IsNotRangamCares = 0)  
            )  
            AND (  
                (@PermissionID = 0 AND NOT EXISTS (  
                    SELECT 1 FROM CandidateRangamworksTxn cr WITH (NOLOCK)  
                    WHERE cr.CandidateID = sms.CandidateID  
                        AND cr.CompanyID = sms.CompanyID  
                ))  
                OR  
                (@PermissionID > 0 AND EXISTS (  
                    SELECT 1 FROM CandidateRangamworksTxn cr WITH (NOLOCK)  
                    WHERE cr.CandidateID = sms.CandidateID  
                        AND cr.CompanyID = sms.CompanyID  
                ))  
            );  
  
        -- Final output  
        SELECT  
            rm.RequirementID,  
            rm.RequirementCode,  
            jtm.JobTitleText,  
            cm.ClientName,  
            am.ZIPCode,  
            am.MainAddress,  
            Inboxcount = @InboxCount,  
            OutBoxCount = @Outboxcount,  
            PhoneCount = @PhoneCount,  
            SMSCount = @SMSCount  
        FROM RequirementMaster rm WITH (NOLOCK)  
        INNER JOIN JobTitleMaster jtm WITH (NOLOCK)   
            ON jtm.JobTitleID = rm.JobTitleID  
        INNER JOIN ClientMaster cm WITH (NOLOCK)  
            ON cm.ClientID = rm.ClientID  
        LEFT JOIN RequirementLocation rl WITH (NOLOCK)   
            ON rl.RequirementID = rm.RequirementID  
        LEFT JOIN Beta_vw_AddressDetail am WITH (NOLOCK)  
            ON rl.AddressID = am.AddressID  
        WHERE rm.CompanyID = @CompanyID  
            AND rm.RequirementID = @RequirementID;  
  
    END TRY  
    BEGIN CATCH  
        EXEC uspErrorHandling;  
    END CATCH  
END;

GO

