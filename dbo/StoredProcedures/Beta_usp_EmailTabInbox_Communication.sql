
CREATE PROCEDURE [Beta_usp_EmailTabInbox_Communication]
/*
	Author		:	Sweta Rana 
	Created date:	15-11-2018
	Description	:	Retrive the Emails
	EmailFolderID :  43 => Inbox 44 => Archive    1  => Talent Matched    3  => Resume Zapper    45 => Spam  46 => Delete  48 => Miscellaneous  21 => Delivery Failure
					FromEmailID    1  => staffing@rangam.com    17 => staffing@sourcepros.com      
 	Parameters	:	EXEC	 [dbo].[Beta_usp_EmailTabInbox_Communication] 
						@PageNo  = 1,  
						@PageSize  = 20,
						@EmailFolderID  = 43,
						@FromEmailID=245,
						@CompanyID =1,
						@ClientID=0,
						@IsArchive=1
*/
--DECLARE
		  @PageNo INT= 1, 
		  @PageSize INT= 50, 
		  @EmailFolderID INT= 43, 
		  @CompanyID INT= 1, 
		  @FromEmailID INT= 0, 
		  @ClientID INT= 0, 
		  @IsArchive BIT= 1
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;
        DECLARE @FirstRec INT;

        SELECT @FirstRec = (@PageNo - 1) * @PageSize;
 
        IF @EmailFolderID IS NULL
           OR @EmailFolderID = 0
            BEGIN
                SET @EmailFolderID = 43;
            END;
        IF(@FromEmailID IS NULL
           OR @FromEmailID = 0) 
            AND (@EmailFolderID IS NULL
                   OR @EmailFolderID = 0)
		  BEGIN
                        SET @EmailFolderID = 48;
            END;

        IF(@EmailFolderID in (1,4,3,16,25,44,45,51,48,21))
            BEGIN
                SET @FromEmailID = 0;
            END;

        IF(@IsArchive = 1)
            BEGIN
                IF(@EmailFolderID = 48)
                    BEGIN
                      ;  WITH EmailReceiveFromSvcIDTemp
                             AS(SELECT EmailReceiveFromSvcID,
                                       COUNT(1) OVER() TCnt,
                                       SUM(CASE
                                               WHEN x.AcknowledgeFlag = 1
                                               THEN 0
                                               ELSE 1
                                           END) OVER() AS UnreadCount,
                                       SUM(CASE
                                               WHEN x.EmailStatusID = 1
                                               THEN 1
                                               ELSE 0
                                           END) OVER() AS ReplyCount
                                FROM
                                (
                                    SELECT ERM.EmailReceiveFromSvcID,
                                           ERM.EmailActualDate,
                                           EackF.AcknowledgeFlag,
                                           esr.EmailStatusID
                                    FROM dbo.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
                                         LEFT OUTER JOIN dbo.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                         LEFT OUTER JOIN EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                                                                                  AND esr.EmailStatusID = 1
                                         LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                    WHERE
							 --(ERR.RequirementID IS NULL) AND (
								 ERM.EmailFolderID = 48
                                    --          OR ERM.EmailFolderID NOT IN(43, 47, 1, 3, 45, 44, 46, 21, 25, 51, 52)
                                    --OR ERM.EmailFolderID IS NULL)
                                         AND ERM.CompanyID = @CompanyID
                                    --AND FromEmailID=@FromEmailID
				    			     
                                    UNION 
                                    SELECT ERM.EmailReceiveFromSvcID,
                                           ERM.EmailActualDate,
                                           EackF.AcknowledgeFlag,
                                           esr.EmailStatusID
                                    FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
                                         LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                         LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                                                                                                           AND esr.EmailStatusID = 1
                                         LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                    WHERE
							 --(ERR.RequirementID IS NULL) AND (
							 ERM.EmailFolderID = 48
                                              --OR ERM.EmailFolderID NOT IN(43, 47, 1, 3, 45, 44, 46, 21, 25, 51, 52)
                                    --OR ERM.EmailFolderID IS NULL)
                                         AND ERM.CompanyID = @CompanyID
                                --AND FromEmailID=@FromEmailID
		  
                                ) X
                                ORDER BY X.EmailActualDate DESC,
                                         x.EmailReceiveFromSvcID
                                OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY)
                             SELECT ERM.EmailReceiveFromSvcID,
                                    EmailFrom,
                                    EmailSubject,
                                    FORMAT(EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
                                    EmailFolderID,
                                    CandidateName = ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), ''),
                                    RM.RequirementCode,
                                    ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag,
                                    CM.CandidateID,
                                    RM.RequirementID,
                                    ERM.EmailActualDate,
                                    UnreadCount,
                                    ReplyCount,
                                    TCnt AS TotalCount,
                                    IsReply = CASE
                                                  WHEN
                             (
                                 SELECT COUNT(0)
                                 FROM EmailSendReceiveTxn EST WITH (NOLOCK)
                                 WHERE EST.EmailReceiveFromSvcID = ESR.EmailReceiveFromSvcID
                                       AND EST.EmailStatusID = 1
                             ) > 0
                                                  THEN 1
                                                  ELSE 0
                                              END,
                                    IsAttachementExist = CASE
                                                             WHEN
                             (
                                 SELECT COUNT(1)
                                 FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
                                 WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                             ) > 0
                                                             THEN 1
                                                             ELSE 0
                                                         END
                             FROM EmailReceiveFromSvcIDTemp T
                                  INNER JOIN dbo.EmailReceiveFromSvcMaster ERM WITH (NOLOCK) ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                  LEFT OUTER JOIN dbo.EmailReceiveFromSvcCandidate ERC WITH (NOLOCK) ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                  LEFT OUTER JOIN CandidateMaster CM WITH (NOLOCK) ON ERC.CandidateID = CM.CandidateID
                                  LEFT OUTER JOIN dbo.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                  LEFT OUTER JOIN dbo.RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = ERR.RequirementID
                                  LEFT OUTER JOIN dbo.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                  LEFT OUTER JOIN dbo.EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                             UNION 
                             SELECT ERM.EmailReceiveFromSvcID,
                                    EmailFrom,
                                    EmailSubject,
                                    FORMAT(EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
                                    EmailFolderID,
                                    CandidateName = ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), ''),
                                    RM.RequirementCode,
                                    ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag,
                                    CM.CandidateID,
                                    RM.RequirementID,
                                    ERM.EmailActualDate,
                                    UnreadCount,
                                    ReplyCount,
                                    TCnt AS TotalCount,
                                    IsReply = CASE
                                                  WHEN
                             (
                                 SELECT COUNT(0)
                                 FROM EmailSendReceiveTxn EST WITH (NOLOCK)
                                 WHERE EST.EmailReceiveFromSvcID = ESR.EmailReceiveFromSvcID
                                       AND EST.EmailStatusID = 1
                             ) > 0
                                                  THEN 1
                                                  ELSE 0
                                              END,
                                    IsAttachementExist = CASE
                                                             WHEN
                             (
                                 SELECT COUNT(1)
                                 FROM dbo.EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
                                 WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                             ) > 0
                                                             THEN 1
                                                             ELSE 0
                                                         END
                             FROM EmailReceiveFromSvcIDTemp T
                                  INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster ERM WITH (NOLOCK) ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                  LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcCandidate ERC WITH (NOLOCK) ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                  LEFT OUTER JOIN CandidateMaster CM WITH (NOLOCK) ON ERC.CandidateID = CM.CandidateID
                                  LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                  LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = ERR.RequirementID
                                  LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                  LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                             ORDER BY ERM.EmailActualDate DESC,
                                      ERM.EmailReceiveFromSvcID;
                    END;
                ELSE
                    BEGIN
                        IF(@FromEmailID IS NOT NULL
                           AND @FromEmailID <> 0)
                            BEGIN
                                IF(@EmailFolderID = 43)
                                    BEGIN
                                        WITH EmailReceiveFromSvcIDTemp
                                             AS(SELECT EmailReceiveFromSvcID,
                                                       COUNT(1) OVER() TCnt,
                                                       SUM(CASE
                                                               WHEN x.AcknowledgeFlag = 1
                                                               THEN 0
                                                               ELSE 1
                                                           END) OVER() AS UnreadCount,
                                                       SUM(CASE
                                                               WHEN x.EmailStatusID = 1
                                                               THEN 1
                                                               ELSE 0
                                                           END) OVER() AS ReplyCount
                                                FROM
                                                (
                                                    SELECT ERM.EmailReceiveFromSvcID,
                                                           ERM.EmailActualDate,
                                                           EackF.AcknowledgeFlag,
                                                           esr.EmailStatusID
                                                    FROM dbo.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
                                                         LEFT OUTER JOIN EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                                                                                                  AND esr.EmailStatusID = 1
                                                         LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                    WHERE ERM.FromEmailID = @FromEmailID
                                                          AND --(
											   ERM.EmailFolderID = 43
                                                               --OR ERM.EmailFolderID NOT IN(47, 44, 45, 46, 1, 3, 21, 51, 52, 48) OR ERM.EmailFolderID IS NULL)
                                                         AND ERM.CompanyID = @CompanyID

                                                    UNION 
                                                    SELECT ERM.EmailReceiveFromSvcID,
                                                           ERM.EmailActualDate,
                                                           EackF.AcknowledgeFlag,
                                                           esr.EmailStatusID
                                                    FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
                                                         LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                                                                                                                           AND esr.EmailStatusID = 1
                                                         LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                    WHERE ERM.FromEmailID = @FromEmailID
											 AND ERM.EmailFolderID = 43
                                                          --AND (ERM.EmailFolderID NOT IN(47, 44, 45, 46, 1, 3, 21, 51, 52, 48) OR ERM.EmailFolderID IS NULL)
                                                         AND ERM.CompanyID = @CompanyID
                                                        
                                                ) X
                                                ORDER BY X.EmailActualDate DESC,
                                                         X.EmailReceiveFromSvcID
                                                OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY)
                                             SELECT ERM.EmailReceiveFromSvcID,
                                                    EmailFrom,
                                                    EmailSubject,
                                                    FORMAT(EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
                                                    EmailFolderID,
                                                    CandidateName = ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), ''),
                                                    RM.RequirementCode,
                                                    ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag,
                                                    CM.CandidateID,
                                                    RM.RequirementID,
                                                    ERM.EmailActualDate,
                                                    UnreadCount,
                                                    ReplyCount,
                                                    TCnt AS TotalCount,
                                                    IsReply = CASE
														  WHEN
															  (
																 SELECT COUNT(0)
																 FROM EmailSendReceiveTxn EST WITH (NOLOCK)
																 WHERE EST.EmailReceiveFromSvcID = ESR.EmailReceiveFromSvcID
																	  AND EST.EmailStatusID = 1
															  ) > 0
																			   THEN 1
																			   ELSE 0
																		    END,
																    IsAttachementExist = CASE
																					    WHEN
															  (
																 SELECT COUNT(1)
																 FROM dbo.EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
																 WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
															  ) > 0
                                                                             THEN 1
                                                                             ELSE 0
                                                                         END
                                             FROM EmailReceiveFromSvcIDTemp T
                                                  INNER JOIN dbo.EmailReceiveFromSvcMaster ERM WITH (NOLOCK) ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN dbo.EmailReceiveFromSvcCandidate ERC WITH (NOLOCK) ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN CandidateMaster CM WITH (NOLOCK) ON ERC.CandidateID = CM.CandidateID
                                                  LEFT OUTER JOIN dbo.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN dbo.RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = ERR.RequirementID
                                                  LEFT OUTER JOIN dbo.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN dbo.EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                             
									UNION 
                                             SELECT ERM.EmailReceiveFromSvcID,
                                                    EmailFrom,
                                                    EmailSubject,
                                                    FORMAT(EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
                                                    EmailFolderID,
                                                    CandidateName = ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), ''),
                                                    RM.RequirementCode,
                                                    ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag,
                                                    CM.CandidateID,
                                                    RM.RequirementID,
                                                    ERM.EmailActualDate,
                                                    UnreadCount,
                                                    ReplyCount,
                                                    TCnt AS TotalCount,
                                                    IsReply = CASE
                                                                  WHEN
                                             (
                                                 SELECT COUNT(0)
                                                 FROM EmailSendReceiveTxn EST WITH (NOLOCK)
                                                 WHERE EST.EmailReceiveFromSvcID = ESR.EmailReceiveFromSvcID
                                                       AND EST.EmailStatusID = 1
                                             ) > 0
                                                                  THEN 1
                                                                  ELSE 0
                                                              END,
                                                    IsAttachementExist = CASE
                                                                             WHEN
                                             (
                                                 SELECT COUNT(1)
                                                 FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
                                                 WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                             ) > 0
                                                                             THEN 1
                                                                             ELSE 0
                                                                         END
                                             FROM EmailReceiveFromSvcIDTemp T
                                                  INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster ERM WITH (NOLOCK) ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcCandidate ERC WITH (NOLOCK) ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN CandidateMaster CM WITH (NOLOCK) ON ERC.CandidateID = CM.CandidateID
                                                  LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = ERR.RequirementID
                                                  LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                             ORDER BY ERM.EmailActualDate DESC,
                                                      ERM.EmailReceiveFromSvcID;
                                    END;
                                ELSE
                                IF(@EmailFolderID <> 43)
                                    BEGIN
							
                                        WITH EmailReceiveFromSvcIDTemp
                                             AS(SELECT EmailReceiveFromSvcID,
                                                       COUNT(1) OVER() TCnt,
                                                       SUM(CASE
                                                               WHEN x.AcknowledgeFlag = 1
                                                               THEN 0
                                                               ELSE 1
                                                           END) OVER() AS UnreadCount,
                                                       SUM(CASE
                                                               WHEN x.EmailStatusID = 1
                                                               THEN 1
                                                               ELSE 0
                                                           END) OVER() AS ReplyCount
                                                FROM
                                                (
                                                    SELECT ERM.EmailReceiveFromSvcID,
                                                           ERM.EmailActualDate,
                                                           EackF.AcknowledgeFlag,
                                                           esr.EmailStatusID
                                                    FROM dbo.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
                                                         LEFT OUTER JOIN EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                                                                                                  AND esr.EmailStatusID = 1
                                                         LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                    WHERE ERM.FromEmailID = @FromEmailID
                                                          AND ERM.EmailFolderID = @EmailFolderID
                                                          AND ERM.CompanyID = @CompanyID
                                                         
                                                    UNION 
                                                    SELECT ERM.EmailReceiveFromSvcID,
                                                           ERM.EmailActualDate,
                                                           EackF.AcknowledgeFlag,
                                                           esr.EmailStatusID
                                                    FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
                                                         LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                                                                                                                           AND esr.EmailStatusID = 1
                                                         LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                    WHERE ERM.FromEmailID = @FromEmailID
                                                          AND ERM.EmailFolderID = @EmailFolderID
                                                          AND ERM.CompanyID = @CompanyID
                                                          
                                                ) X
                                                ORDER BY X.EmailActualDate DESC,
                                                         X.EmailReceiveFromSvcID
                                                OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY)
                                             SELECT ERM.EmailReceiveFromSvcID,
                                                    EmailFrom,
                                                    EmailSubject,
                                                    FORMAT(EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
                                                    EmailFolderID,
                                                   CandidateName = ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), ''),
                                                    RM.RequirementCode,
                                                    ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag,
                                                    CM.CandidateID,
                                                    RM.RequirementID,
                                                    ERM.EmailActualDate,
                                                    UnreadCount,
                                                    ReplyCount,
                                                    TCnt AS TotalCount,
                                                    IsReply = CASE
                                                                  WHEN
                                             (
                                                 SELECT COUNT(0)
                                                 FROM EmailSendReceiveTxn EST WITH (NOLOCK)
                                                 WHERE EST.EmailReceiveFromSvcID = ESR.EmailReceiveFromSvcID
                                                       AND EST.EmailStatusID = 1
                                             ) > 0
                                                                  THEN 1
                                                                  ELSE 0
                                                              END,
                                                    IsAttachementExist = CASE
                                                                             WHEN
                                             (
                                                 SELECT COUNT(1)
                                                 FROM dbo.EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
                                                 WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                             ) > 0
                                                                             THEN 1
                                                                             ELSE 0
                                                                         END
                                             FROM EmailReceiveFromSvcIDTemp T
                                                  INNER JOIN dbo.EmailReceiveFromSvcMaster ERM WITH (NOLOCK) ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN dbo.EmailReceiveFromSvcCandidate ERC WITH (NOLOCK) ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN CandidateMaster CM WITH (NOLOCK) ON ERC.CandidateID = CM.CandidateID
                                                  LEFT OUTER JOIN dbo.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN dbo.RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = ERR.RequirementID
                                                  LEFT OUTER JOIN dbo.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN dbo.EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                             UNION 
                                             SELECT ERM.EmailReceiveFromSvcID,
                                                    EmailFrom,
                                                    EmailSubject,
                                                    FORMAT(EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
                                                    EmailFolderID,
                                                     CandidateName = ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), ''),
                                                    RM.RequirementCode,
                                                    ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag,
                                                    CM.CandidateID,
                                                    RM.RequirementID,
                                                    ERM.EmailActualDate,
                                                    UnreadCount,
                                                    ReplyCount,
                                                    TCnt AS TotalCount,
                                                    IsReply = CASE
                                                                  WHEN
                                             (
                                                 SELECT COUNT(0)
                                                 FROM EmailSendReceiveTxn EST WITH (NOLOCK)
                                                 WHERE EST.EmailReceiveFromSvcID = ESR.EmailReceiveFromSvcID
                                                       AND EST.EmailStatusID = 1
                                             ) > 0
                                                                  THEN 1
                                                                  ELSE 0
                                                              END,
                                                    IsAttachementExist = CASE
                                                                             WHEN
                                             (
                                                 SELECT COUNT(1)
                                                 FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
                                                 WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                             ) > 0
                                                                             THEN 1
                                                                             ELSE 0
                                                                         END
                                             FROM EmailReceiveFromSvcIDTemp T
                                                  INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster ERM WITH (NOLOCK) ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcCandidate ERC WITH (NOLOCK) ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN CandidateMaster CM WITH (NOLOCK) ON ERC.CandidateID = CM.CandidateID
                                                  LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = ERR.RequirementID
                                                  LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                             ORDER BY ERM.EmailActualDate DESC,
                                                      ERM.EmailReceiveFromSvcID
                                             OPTION(RECOMPILE);
                                    END;
                            END;
                        ELSE
                        IF(@FromEmailID IS NULL
                           OR @FromEmailID = 0)
                            BEGIN
                                IF(@EmailFolderID = 43)
                                    BEGIN
							  --Select 'Folder Id is 3', @FromEmailID as FromEmailID,@EmailFolderID as EmailFolderID;
                                        WITH EmailReceiveFromSvcIDTemp
                                             AS(SELECT EmailReceiveFromSvcID,
                                                       COUNT(1) OVER() TCnt,
                                                       SUM(CASE
                                                               WHEN x.AcknowledgeFlag = 1
                                                               THEN 0
                                                               ELSE 1
                                                           END) OVER() AS UnreadCount,
                                                       SUM(CASE
                                                               WHEN x.EmailStatusID = 1
                                                               THEN 1
                                                               ELSE 0
                                                           END) OVER() AS ReplyCount
                                                FROM
                                                (
                                                    SELECT ERM.EmailReceiveFromSvcID,
                                                           ERM.EmailActualDate,
                                                           EackF.AcknowledgeFlag,
                                                           esr.EmailStatusID
                                                    FROM dbo.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
                                                         LEFT OUTER JOIN dbo.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                         LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = ERR.RequirementID
                                                         LEFT OUTER JOIN EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                                                                                                  AND esr.EmailStatusID = 1
                                                         LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                    WHERE ERM.EmailFolderID = 43
                                                               --OR ERM.EmailFolderID NOT IN(47, 44, 45, 46, 1, 3, 21, 51, 52, 48) OR ERM.EmailFolderID IS NULL)
                                                         AND ERM.CompanyID = @CompanyID
                                                        
                                                    UNION 
                                                    SELECT ERM.EmailReceiveFromSvcID,
                                                           ERM.EmailActualDate,
                                                           EackF.AcknowledgeFlag,
                                                           esr.EmailStatusID
                                                    FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
                                                         LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                         LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = ERR.RequirementID
                                                         LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                                                                                                                           AND esr.EmailStatusID = 1
                                                         LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                    WHERE ERM.EmailFolderID = 43
                                                          --AND (ERM.EmailFolderID NOT IN(47, 44, 45, 46, 1, 3, 21, 51, 52, 48)OR ERM.EmailFolderID IS NULL)
                                                         AND ERM.CompanyID = @CompanyID
                                                         
                                                ) X
                                                ORDER BY X.EmailActualDate DESC,
                                                         X.EmailReceiveFromSvcID
                                                OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY)
                                             SELECT ERM.EmailReceiveFromSvcID,
                                                    EmailFrom,
                                                    EmailSubject,
                                                    FORMAT(EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
                                                    EmailFolderID,
                                                    CandidateName = ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), ''),
                                                    RM.RequirementCode,
                                                    ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag,
                                                    CM.CandidateID,
                                                    RM.RequirementID,
                                                    ERM.EmailActualDate,
                                                    UnreadCount,
                                                    ReplyCount,
                                                    TCnt AS TotalCount,
                                                    IsReply = CASE
                                                                  WHEN
                                             (
                                                 SELECT COUNT(0)
                                                 FROM EmailSendReceiveTxn EST WITH (NOLOCK)
                                                 WHERE EST.EmailReceiveFromSvcID = ESR.EmailReceiveFromSvcID
                                                       AND EST.EmailStatusID = 1
                                             ) > 0
                                                                  THEN 1
                                                                  ELSE 0
                                                              END,
                                                    IsAttachementExist = CASE
                                                                             WHEN
                                             (
                                                 SELECT COUNT(1)
                                                 FROM dbo.EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
                                                 WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                             ) > 0
                                                                             THEN 1
                                                                             ELSE 0
                                                                         END
                                             FROM EmailReceiveFromSvcIDTemp T
                                                  INNER JOIN dbo.EmailReceiveFromSvcMaster ERM WITH (NOLOCK) ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN dbo.EmailReceiveFromSvcCandidate ERC WITH (NOLOCK) ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN CandidateMaster CM WITH (NOLOCK) ON ERC.CandidateID = CM.CandidateID
                                                  LEFT OUTER JOIN dbo.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = ERR.RequirementID
                                                  LEFT OUTER JOIN dbo.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN dbo.EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                             UNION 
                                             SELECT ERM.EmailReceiveFromSvcID,
                                                    EmailFrom,
                                                    EmailSubject,
                                                    FORMAT(EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
                                                    EmailFolderID,
                                                     CandidateName = ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), ''),
                                                    RM.RequirementCode,
                                                    ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag,
                                                    CM.CandidateID,
                                                    RM.RequirementID,
                                                    ERM.EmailActualDate,
                                                    UnreadCount,
                                                    ReplyCount,
                                                    TCnt AS TotalCount,
                                                    IsReply = CASE
                                                                  WHEN
                                             (
                                                 SELECT COUNT(0)
                                                 FROM EmailSendReceiveTxn EST WITH (NOLOCK)
                                                 WHERE EST.EmailReceiveFromSvcID = ESR.EmailReceiveFromSvcID
                                                       AND EST.EmailStatusID = 1
                                             ) > 0
                                                                  THEN 1
                                                                  ELSE 0
                                                              END,
                                                    IsAttachementExist = CASE
                                                                             WHEN
                                             (
                                                 SELECT COUNT(1)
                                                 FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
                                                 WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                             ) > 0
                                                                             THEN 1
                                                                             ELSE 0
                                                                         END
                                             FROM EmailReceiveFromSvcIDTemp T
                                                  INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster ERM WITH (NOLOCK) ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcCandidate ERC WITH (NOLOCK) ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN CandidateMaster CM WITH (NOLOCK) ON ERC.CandidateID = CM.CandidateID
                                                  LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = ERR.RequirementID
                                                  LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                             ORDER BY ERM.EmailActualDate DESC,
                                                      ERM.EmailReceiveFromSvcID
                                             OPTION(RECOMPILE);
                                    END;
                                ELSE
                                IF(@EmailFolderID <> 43)
                                    BEGIN
							 
                                        ;WITH EmailReceiveFromSvcIDTemp
                                             AS(SELECT EmailReceiveFromSvcID,
                                                       COUNT(1) OVER() TCnt,
                                                       SUM(CASE
                                                               WHEN x.AcknowledgeFlag = 1
                                                               THEN 0
                                                               ELSE 1
                                                           END) OVER() AS UnreadCount,
                                                       SUM(CASE
                                                               WHEN x.EmailStatusID = 1
                                                               THEN 1
                                                               ELSE 0
                                                           END) OVER() AS ReplyCount
                                                FROM
                                                (
                                                    SELECT ERM.EmailReceiveFromSvcID,
                                                           ERM.EmailActualDate,
                                                           EackF.AcknowledgeFlag,
                                                           esr.EmailStatusID
                                                    FROM dbo.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
                                                         LEFT OUTER JOIN dbo.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                         LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = ERR.RequirementID
                                                         LEFT OUTER JOIN EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                                                                                                  AND esr.EmailStatusID = 1
                                                         LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                    WHERE ERM.EmailFolderID = @EmailFolderID
                                                          AND ERM.CompanyID = @CompanyID
                                                    UNION 
                                                    SELECT ERM.EmailReceiveFromSvcID,
                                                           ERM.EmailActualDate,
                                                           EackF.AcknowledgeFlag,
                                                           esr.EmailStatusID
                                                    FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
                                                         LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                         LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = ERR.RequirementID
                                                         LEFT OUTER JOIN EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                                                                                                  AND esr.EmailStatusID = 1
                                                         LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                    WHERE  ERM.EmailFolderID = @EmailFolderID
                                                          AND ERM.CompanyID = @CompanyID
                                                ) X
                                                ORDER BY X.EmailActualDate DESC,
                                                         X.EmailReceiveFromSvcID
                                                OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY)
                                             SELECT ERM.EmailReceiveFromSvcID,
                                                    EmailFrom,
                                                    EmailSubject,
                                                    FORMAT(EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
                                                    EmailFolderID,
                                                     CandidateName = ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), ''),
                                                    RM.RequirementCode,
                                                    ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag,
                                                    CM.CandidateID,
                                                    RM.RequirementID,
                                                    ERM.EmailActualDate,
                                                    UnreadCount,
                                                    ReplyCount,
                                                    TCnt AS TotalCount,
                                                    IsReply = CASE
                                                                  WHEN
                                             (
                                                 SELECT COUNT(0)
                                                 FROM EmailSendReceiveTxn EST WITH (NOLOCK)
                                                 WHERE EST.EmailReceiveFromSvcID = ESR.EmailReceiveFromSvcID
                                                       AND EST.EmailStatusID = 1
                                             ) > 0
                                                                  THEN 1
                                                                  ELSE 0
                                                              END,
                                                    IsAttachementExist = CASE
                                                                             WHEN
                                             (
                                                 SELECT COUNT(1)
                                                 FROM dbo.EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
                                                 WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                             ) > 0
                                                                             THEN 1
                                                                             ELSE 0
                                                                         END
                                             FROM EmailReceiveFromSvcIDTemp T
                                                  INNER JOIN dbo.EmailReceiveFromSvcMaster ERM WITH (NOLOCK) ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN dbo.EmailReceiveFromSvcCandidate ERC WITH (NOLOCK) ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN CandidateMaster CM WITH (NOLOCK) ON ERC.CandidateID = CM.CandidateID
                                                  LEFT OUTER JOIN dbo.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN dbo.RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = ERR.RequirementID
                                                  LEFT OUTER JOIN dbo.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN dbo.EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                             UNION 
                                             SELECT ERM.EmailReceiveFromSvcID,
                                                    EmailFrom,
                                                    EmailSubject,
                                                    FORMAT(EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
                                                    EmailFolderID,
                                                    CandidateName = ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), ''),
                                                    RM.RequirementCode,
                                                    ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag,
                                                    CM.CandidateID,
                                                    RM.RequirementID,
                                                    ERM.EmailActualDate,
                                                    UnreadCount,
                                                    ReplyCount,
                                                    TCnt AS TotalCount,
                                                    IsReply = CASE
                                                                  WHEN
                                             (
                                                 SELECT COUNT(0)
                                                 FROM EmailSendReceiveTxn EST WITH (NOLOCK)
                                                 WHERE EST.EmailReceiveFromSvcID = ESR.EmailReceiveFromSvcID
                                                       AND EST.EmailStatusID = 1
                                             ) > 0
                                                                  THEN 1
                                                                  ELSE 0
                                                              END,
                                                    IsAttachementExist = CASE
                                                                             WHEN
                                             (
                                                 SELECT COUNT(1)
                                                 FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
                                                 WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                             ) > 0
                                                                             THEN 1
                                                                             ELSE 0
                                                                         END
                                             FROM EmailReceiveFromSvcIDTemp T
                                                  INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster ERM WITH (NOLOCK) ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcCandidate ERC WITH (NOLOCK) ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN CandidateMaster CM WITH (NOLOCK) ON ERC.CandidateID = CM.CandidateID
                                                  LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = ERR.RequirementID
                                                  LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                                  LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                             ORDER BY ERM.EmailActualDate DESC,
                                                      ERM.EmailReceiveFromSvcID  
                                             --OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY	 
                                             OPTION(RECOMPILE);
                                    END;
                            END;
                    END;
            END;
        IF(@IsArchive = 0)
            BEGIN
                IF(@EmailFolderID = 48)
                    BEGIN
                        WITH EmailReceiveFromSvcIDTemp
                             AS(SELECT ERM.EmailReceiveFromSvcID,
                                       COUNT(1) OVER() TCnt,
                                       SUM(CASE
                                               WHEN EackF.AcknowledgeFlag = 1
                                               THEN 0
                                               ELSE 1
                                           END) OVER() AS UnreadCount,
                                       SUM(CASE
                                               WHEN ESR.EmailStatusID = 1
                                               THEN 1
                                               ELSE 0
                                           END) OVER() AS ReplyCount
                                FROM EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
                                     LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                     LEFT OUTER JOIN EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                                                                              AND esr.EmailStatusID = 1
                                     LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                WHERE(ERR.RequirementID IS NULL)
                                     AND ERM.EmailFolderID = 48
                                          --OR ERM.EmailFolderID NOT IN(43, 47, 1, 3, 45, 44, 46, 21, 25, 51, 52) OR ERM.EmailFolderID IS NULL)
                                     AND ERM.CompanyID = 1 
                                --AND FromEmailID=@FromEmailID
                                ORDER BY ERM.EmailActualDate DESC,
                                         ERM.EmailReceiveFromSvcID
                                OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY)
                             SELECT ERM.EmailReceiveFromSvcID,
                                    EmailFrom,
                                    EmailSubject,
                                    FORMAT(EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
                                    EmailFolderID,
                                    CandidateName = ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), ''),
                                    RM.RequirementCode,
                                    ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag,
                                    CM.CandidateID,
                                    RM.RequirementID,
                                    ERM.EmailActualDate,
                                    UnreadCount,
                                    ReplyCount,
                                    TCnt AS TotalCount,
                                    IsReply = CASE
                                                  WHEN
                             (
                                 SELECT COUNT(0)
                                 FROM EmailSendReceiveTxn EST WITH (NOLOCK)
                                 WHERE EST.EmailReceiveFromSvcID = ESR.EmailReceiveFromSvcID
                                       AND EST.EmailStatusID = 1
                             ) > 0
                                                  THEN 1
                                                  ELSE 0
                                              END,
                                    IsAttachementExist = CASE
                                                             WHEN
                             (
                                 SELECT COUNT(1)
                                 FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
                                 WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                             ) > 0
                                                             THEN 1
                                                             ELSE 0
                                                         END
                             FROM EmailReceiveFromSvcIDTemp T
                                  INNER JOIN dbo.EmailReceiveFromSvcMaster ERM WITH (NOLOCK) ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                  LEFT OUTER JOIN dbo.EmailReceiveFromSvcCandidate ERC WITH (NOLOCK) ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                  LEFT OUTER JOIN CandidateMaster CM WITH (NOLOCK) ON ERC.CandidateID = CM.CandidateID
                                  LEFT OUTER JOIN dbo.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                  LEFT OUTER JOIN dbo.RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = ERR.RequirementID
                                  LEFT OUTER JOIN dbo.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                  LEFT OUTER JOIN dbo.EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                             ORDER BY ERM.EmailActualDate DESC,
                                      ERM.EmailReceiveFromSvcID;
                    END;
                ELSE
                IF(@FromEmailID IS NOT NULL
                   AND @FromEmailID <> 0)
                    BEGIN
                        IF(@EmailFolderID = 43)
                            BEGIN
                                WITH EmailReceiveFromSvcIDTemp
                                     AS(SELECT ERM.EmailReceiveFromSvcID,
                                               COUNT(1) OVER() TCnt,
                                               SUM(CASE
                                                       WHEN EackF.AcknowledgeFlag = 1
                                                       THEN 0
                                                       ELSE 1
                                                   END) OVER() AS UnreadCount,
                                               SUM(CASE
                                                       WHEN ESR.EmailStatusID = 1
                                                       THEN 1
                                                       ELSE 0
                                                   END) OVER() AS ReplyCount
                                        FROM EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
                                             LEFT OUTER JOIN EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                                                                                      AND esr.EmailStatusID = 1
                                             LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                        WHERE ERM.FromEmailID = @FromEmailID
								    AND ERM.EmailFolderID = 43
                                              --AND (ERM.EmailFolderID NOT IN(47, 44, 45, 46, 1, 3, 21, 51, 52) OR ERM.EmailFolderID IS NULL)
                                             AND ERM.CompanyID = @CompanyID
                                        ORDER BY ERM.EmailActualDate DESC,
                                                 ERM.EmailReceiveFromSvcID
                                        OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY)
                                     SELECT ERM.EmailReceiveFromSvcID,
                                            EmailFrom,
                                            EmailSubject,
                                            FORMAT(EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
                                            EmailFolderID,
                                            CandidateName = ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), ''),
                                            RM.RequirementCode,
                                            ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag,
                                            CM.CandidateID,
                                            RM.RequirementID,
                                            ERM.EmailActualDate,
                                            UnreadCount,
                                            ReplyCount,
                                            TCnt AS TotalCount,
                                            IsReply = CASE
                                                          WHEN
                                     (
                                         SELECT COUNT(0)
                                         FROM EmailSendReceiveTxn EST WITH (NOLOCK)
                                         WHERE EST.EmailReceiveFromSvcID = ESR.EmailReceiveFromSvcID
                                               AND EST.EmailStatusID = 1
                                     ) > 0
                                                          THEN 1
                                                          ELSE 0
                                                      END,
                                            IsAttachementExist = CASE
                                                                     WHEN
                                     (
                                         SELECT COUNT(1)
                                         FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
                                         WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                     ) > 0
                                                                     THEN 1
                                                                     ELSE 0
                                                                 END
                                     FROM EmailReceiveFromSvcIDTemp T
                                          INNER JOIN EmailReceiveFromSvcMaster ERM WITH (NOLOCK) ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                          LEFT OUTER JOIN EmailReceiveFromSvcCandidate ERC WITH (NOLOCK) ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                          LEFT OUTER JOIN CandidateMaster CM WITH (NOLOCK) ON ERC.CandidateID = CM.CandidateID
                                          LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                          LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = ERR.RequirementID
                                          LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                          LEFT OUTER JOIN EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                     ORDER BY ERM.EmailActualDate DESC,
                                              ERM.EmailReceiveFromSvcID
                                     OPTION(RECOMPILE);
                            END;
                        ELSE
                        IF(@EmailFolderID <> 43)
                            BEGIN
                                WITH EmailReceiveFromSvcIDTemp
                                     AS(SELECT ERM.EmailReceiveFromSvcID,
                                               COUNT(1) OVER() TCnt,
                                               SUM(CASE
                                                       WHEN EackF.AcknowledgeFlag = 1
                                                       THEN 0
                                                       ELSE 1
                                                   END) OVER() AS UnreadCount,
                                               SUM(CASE
                                                       WHEN ESR.EmailStatusID = 1
                                                       THEN 1
                                                       ELSE 0
                                                   END) OVER() AS ReplyCount
                                        FROM EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
                                             LEFT OUTER JOIN EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                                                                                      AND esr.EmailStatusID = 1
                                             LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                        WHERE ERM.FromEmailID = @FromEmailID
                                              AND ERM.EmailFolderID = @EmailFolderID
                                              AND ERM.CompanyID = @CompanyID
                                        ORDER BY ERM.EmailActualDate DESC,
                                                 ERM.EmailReceiveFromSvcID
                                        OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY)
                                     SELECT ERM.EmailReceiveFromSvcID,
                                            EmailFrom,
                                            EmailSubject,
                                            FORMAT(EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
                                            EmailFolderID,
                                            CandidateName = ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), ''),
                                            RM.RequirementCode,
                                            ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag,
                                            CM.CandidateID,
                                            RM.RequirementID,
                                            ERM.EmailActualDate,
                                            UnreadCount,
                                            ReplyCount,
                                            TCnt AS TotalCount,
                                            IsReply = CASE
                                                          WHEN
                                     (
                                         SELECT COUNT(0)
                                         FROM EmailSendReceiveTxn EST WITH (NOLOCK)
                                         WHERE EST.EmailReceiveFromSvcID = ESR.EmailReceiveFromSvcID
                                               AND EST.EmailStatusID = 1
                                     ) > 0
                                                          THEN 1
                                                          ELSE 0
                                                      END,
                                            IsAttachementExist = CASE
                                                                     WHEN
                                     (
                                         SELECT COUNT(1)
                                         FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
                                         WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                     ) > 0
                                                                     THEN 1
                                                                     ELSE 0
                                                                 END
                                     FROM EmailReceiveFromSvcIDTemp T
                                          INNER JOIN EmailReceiveFromSvcMaster ERM WITH (NOLOCK) ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                          LEFT OUTER JOIN EmailReceiveFromSvcCandidate ERC WITH (NOLOCK) ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                          LEFT OUTER JOIN CandidateMaster CM WITH (NOLOCK) ON ERC.CandidateID = CM.CandidateID
                                          LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                          LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = ERR.RequirementID
                                          LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                          LEFT OUTER JOIN EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                     ORDER BY ERM.EmailActualDate DESC,
                                              ERM.EmailReceiveFromSvcID
                                     OPTION(RECOMPILE);
                            END;
                    END;
                ELSE
                IF(@FromEmailID IS NULL
                   OR @FromEmailID = 0)
                    BEGIN
                        IF(@EmailFolderID = 43)
                            BEGIN
                                WITH EmailReceiveFromSvcIDTemp
                                     AS(SELECT ERM.EmailReceiveFromSvcID,
                                               COUNT(1) OVER() TCnt,
                                               SUM(CASE
                                                       WHEN EackF.AcknowledgeFlag = 1
                                                       THEN 0
                                                       ELSE 1
                                                   END) OVER() AS UnreadCount,
                                               SUM(CASE
                                                       WHEN ESR.EmailStatusID = 1
                                                       THEN 1
                                                       ELSE 0
                                                   END) OVER() AS ReplyCount
                                        FROM EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
                                             LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                             LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = ERR.RequirementID
                                             LEFT OUTER JOIN EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                                                                                      AND esr.EmailStatusID = 1
                                             LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                        WHERE ERM.EmailFolderID  = 43
                                              --AND (ERM.EmailFolderID NOT IN(47, 44, 45, 46, 1, 3, 21, 51, 52)OR ERM.EmailFolderID IS NULL)
                                             AND ERM.CompanyID = @CompanyID
                                        ORDER BY ERM.EmailActualDate DESC,
                                                 ERM.EmailReceiveFromSvcID
                                        OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY)
                                     SELECT ERM.EmailReceiveFromSvcID,
                                            EmailFrom,
                                            EmailSubject,
                                            FORMAT(EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
                                            EmailFolderID,
                                            CandidateName = ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), ''),
                                            RM.RequirementCode,
                                            ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag,
                                            CM.CandidateID,
                                            RM.RequirementID,
                                            ERM.EmailActualDate,
                                            UnreadCount,
                                            ReplyCount,
                                            TCnt AS TotalCount,
                                            IsReply = CASE
                                                          WHEN
                                     (
                                         SELECT COUNT(0)
                                         FROM EmailSendReceiveTxn EST WITH (NOLOCK)
                                         WHERE EST.EmailReceiveFromSvcID = ESR.EmailReceiveFromSvcID
                                               AND EST.EmailStatusID = 1
                                     ) > 0
                                                          THEN 1
                                                          ELSE 0
                                                      END,
                                            IsAttachementExist = CASE
                                                                     WHEN
                                     (
                                         SELECT COUNT(1)
                                         FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
                                         WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                     ) > 0
                                                                     THEN 1
                                                                     ELSE 0
                                                                 END
                                     FROM EmailReceiveFromSvcIDTemp T
                                          INNER JOIN EmailReceiveFromSvcMaster ERM WITH (NOLOCK) ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                          LEFT OUTER JOIN EmailReceiveFromSvcCandidate ERC WITH (NOLOCK) ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                          LEFT OUTER JOIN CandidateMaster CM WITH (NOLOCK) ON ERC.CandidateID = CM.CandidateID
                                          LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                          LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = ERR.RequirementID
                                          LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                          LEFT OUTER JOIN EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                     ORDER BY ERM.EmailActualDate DESC,
                                              ERM.EmailReceiveFromSvcID
                                     OPTION(RECOMPILE);
                            END;
                        ELSE
                        IF(@EmailFolderID <> 43)
                            BEGIN
                                WITH EmailReceiveFromSvcIDTemp
                                     AS(SELECT ERM.EmailReceiveFromSvcID,
                                               COUNT(1) OVER() TCnt,
                                               SUM(CASE
                                                       WHEN EackF.AcknowledgeFlag = 1
                                                       THEN 0
                                                       ELSE 1
                                                   END) OVER() AS UnreadCount,
                                               SUM(CASE
                                                       WHEN ESR.EmailStatusID = 1
                                                       THEN 1
                                                       ELSE 0
                                                   END) OVER() AS ReplyCount
                                        FROM EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
                                             LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                             LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = ERR.RequirementID
                                             LEFT OUTER JOIN EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                                                                                      AND esr.EmailStatusID = 1
                                             LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                        WHERE ERM.EmailFolderID = @EmailFolderID 
                                              AND ERM.CompanyID = @CompanyID
                                        ORDER BY ERM.EmailActualDate DESC,
                                                 ERM.EmailReceiveFromSvcID
                                        OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY)
                                     SELECT ERM.EmailReceiveFromSvcID,
                                            EmailFrom,
                                            EmailSubject,
                                            FORMAT(EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
                                            EmailFolderID,
                                            CandidateName = ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), ''),
                                            RM.RequirementCode,
                                            ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag,
                                            CM.CandidateID,
                                            RM.RequirementID,
                                            ERM.EmailActualDate,
                                            UnreadCount,
                                            ReplyCount,
                                            TCnt AS TotalCount,
                                            IsReply = CASE
                                                          WHEN
                                     (
                                         SELECT COUNT(0)
                                         FROM EmailSendReceiveTxn EST WITH (NOLOCK)
                                         WHERE EST.EmailReceiveFromSvcID = ESR.EmailReceiveFromSvcID
                                               AND EST.EmailStatusID = 1
                                     ) > 0
                                                          THEN 1
                                                          ELSE 0
                                                      END,
                                            IsAttachementExist = CASE
                                                                     WHEN
                                     (
                                         SELECT COUNT(1)
                                         FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
                                         WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                     ) > 0
                                                                     THEN 1
                                                                     ELSE 0
                                                                 END
                                     FROM EmailReceiveFromSvcIDTemp T
                                          INNER JOIN EmailReceiveFromSvcMaster ERM WITH (NOLOCK) ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                          LEFT OUTER JOIN EmailReceiveFromSvcCandidate ERC WITH (NOLOCK) ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                          LEFT OUTER JOIN CandidateMaster CM WITH (NOLOCK) ON ERC.CandidateID = CM.CandidateID
                                          LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                          LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = ERR.RequirementID
                                          LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                          LEFT OUTER JOIN EmailSendReceiveTxn ESR WITH (NOLOCK) ON ESR.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
                                     ORDER BY ERM.EmailActualDate DESC,
                                              ERM.EmailReceiveFromSvcID
                                     OPTION(RECOMPILE);
                            END;
                    END;;
            END;
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
END;

GO

