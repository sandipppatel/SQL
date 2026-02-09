CREATE PROCEDURE [dbo].[Beta_usp_RequirementEmailOutbox_Communication]
/*
Author        : Sweta rana
Created date: 17-12-2018
Reason        : Name convention
Description : Requirement outbox list
Parameters : EXEC  [dbo].[Beta_usp_RequirementEmailOutbox_Communication]
@IsRangamCares=true,
@PageNo  = 1,
@PageSize  = 20,
@RequirementID = 55007,
@IsArchived= true,
@SearchString='""',
@ComapnyID=1,
@RoleID = 1

Select Count(1) from (
Select Distinct etc.EmailToCandidateID, SPL.Data
FROM EmailToCandidate etc WITH (nolock)
CROSS apply dbo.Split(etc.Emailto,';') SPL
Where etc.RequirementID = @RequirementID
AND etc.CompanyID = @ComapnyID)x
1 | Haresh Kyada| 21-AUG-2025  | RangamWorks Group policy apply for role
--1.  Sunil Jadhav      10-Sept-2025    Hide RW Candidate due to security reasons
2| Haresh Kyada| 01-OCT-2025  |remove hide RW Candidate due to security reasons
*/
--DECLARE
@IsRangamCares bit= 1,
@PageNo INT= 1,
@PageSize INT= 20,
@RequirementID INT= 0,
@IsArchived bit= 1,
@SearchString VARCHAR(100)= '""',
@ComapnyID TINYINT= 1,
@RoleID INT= 0,
@UserID INT=0
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON

        DECLARE @FirstRec INT;
        SELECT @FirstRec = (@PageNo - 1) * @PageSize;

        DECLARE @PermissionID INT,
                @CheckPermissionID INT = 0;

        SELECT @CheckPermissionID = KeyValue
        FROM AppConfig WITH (NOLOCK)
        WHERE KeyText = 'RangamWorks-Groups';

        SELECT @PermissionID = PermissionID
        FROM UserPermission WITH (NOLOCK)
        WHERE UserID = @UserID
          AND PermissionID = @CheckPermissionID;

        SET @PermissionID = ISNULL(@PermissionID, 0);

        IF(@SearchString IS NULL OR @SearchString = '')
        BEGIN
            SET @SearchString = '""';
        END;

        IF OBJECT_ID('tempdb..#TEMPReq') IS NOT NULL
        BEGIN
            DROP TABLE #TEMPReq;
        END

        SELECT etc.EmailToCandidateID,
               EmailTo = ISNULL(CM.Email, etc.EmailTo),
               FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate,
               ETXN.CandidateID,
               CM.CandidateName
        INTO #TEMPReq
        FROM EmailToCandidate etc WITH (nolock)
            LEFT OUTER JOIN EmailToCandidateTxn ETXN WITH (nolock)
                ON ETXN.EmailToCandidateID = etc.EmailToCandidateID
            LEFT OUTER JOIN EmailToCandidateReadFlag ERF WITH (nolock)
                ON ETXN.EmailToCandidateTxnID = ERF.EmailToCandidateTxnID
            LEFT OUTER JOIN vw_CandidateBasicSearch cm WITH (nolock)
                ON cm.CandidateID = ETXN.CandidateID
            INNER JOIN UserMaster UM WITH (NOLOCK)
                ON UM.UserID = etc.UserID
        WHERE etc.RequirementID = @RequirementID
          AND etc.CompanyID = @ComapnyID
          AND (
            -- Case 1: Login user PermissionID = 0
            (@PermissionID = 0
                AND (
                    (ETXN.CandidateID IS NULL
                        AND NOT EXISTS (
                            SELECT 1
                            FROM UserPermission UP WITH (NOLOCK)
                            WHERE UP.UserID = etc.UserID
                              AND UP.PermissionID = @CheckPermissionID
                        )
                    )
                    OR
                    (ETXN.CandidateID IS NOT NULL
                        AND NOT EXISTS (
                            SELECT 1
                            FROM CandidateRangamworksTxn cr WITH (NOLOCK)
                            WHERE cr.CompanyID = ETXN.CompanyID
                              AND cr.CandidateID = ETXN.CandidateID
                        )
                    )
                )
            )
            OR
            -- Case 2: Login user PermissionID > 0
            (@PermissionID > 0
                AND (
                    (ETXN.CandidateID IS NULL
                        AND EXISTS (
                            SELECT 1
                            FROM UserPermission UP WITH (NOLOCK)
                            WHERE UP.UserID = etc.UserID
                              AND UP.PermissionID = @CheckPermissionID
                        )
                    )
                    OR
                    (ETXN.CandidateID IS NOT NULL
                        AND EXISTS (
                            SELECT 1
                            FROM CandidateRangamworksTxn cr WITH (NOLOCK)
                            WHERE cr.CompanyID = ETXN.CompanyID
                              AND cr.CandidateID = ETXN.CandidateID
                        )
                    )
                )
            )
          )
        --Select *from #TEMPReq

        IF (@RoleID = 23)
        BEGIN
            IF (@IsArchived = 1)
            BEGIN
                SELECT *,
                       COUNT(1) OVER () AS TotalCount
                FROM
                (
                    SELECT ETC.EmailToCandidateID,
                           ETC.EmailTo,
                           ETC1.EmailSubject,
                           ETC1.EmailBody,
                           EmailReadDate,
                           FORMAT(etc1.EmailSentDate, 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate,
                           CandidateID,
                           CandidateName,
                           UM.DisplayUserName + ' X ' + ISNULL(um.Extension, 00) AS SentBy,
                           RequirementID,
                           UM.RoleID,
                           IsAttachementExist = CASE
                                                    WHEN (
                                                             SELECT COUNT(1)
                                                             FROM EmailToCandidateAttachment ESAT WITH (NOLOCK)
                                                             WHERE ESAT.EmailToCandidateID = etc.EmailToCandidateID
                                                         ) > 0
                                                    THEN 1
                                                    ELSE 0
                                                END
                    FROM #TEMPReq ETC
                        LEFT JOIN EmailToCandidate ETC1 WITH (nolock)
                            ON ETC1.EmailToCandidateID = ETC.EmailToCandidateID
                        LEFT OUTER JOIN UserMaster UM WITH (NOLOCK)
                            ON UM.UserID = etc1.UserID
                    WHERE --UM.RoleID = 23 AND
                    (
                        (@SearchString <> '""'
                            AND (
                                (
                                    EXISTS
                                    (
                                        SELECT 1
                                        FROM vw_CandidateBasicSearch CM WITH (NOLOCK)
                                        WHERE ETC.CandidateID = CM.CandidateID
                                          AND CONTAINS((CM.FirstName, CM.LastName, CM.Email, CM.Mobile), @SearchString)
                                    )
                                )
                                OR
                                (CONTAINS((etc1.EmailSubject, etc1.EmailBody, etc1.EmailTo), @SearchString))
                            )
                        )
                        OR
                        (@SearchString = '""' AND 1 = 1)
                    )

                    UNION ALL

                    SELECT etc.EmailToCandidateID,
                           EmailTo = ISNULL(CM.Email, etc.EmailTo),
                           etc.EmailSubject,
                           etc.EmailBody,
                           FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate,
                           FORMAT(etc.EmailSentDate, 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate,
                           ETXN.CandidateID,
                           CandidateName = (ISNULL(cm.FirstName, '') + '' + ISNULL(cm.LastName, '')),
                           UM.DisplayUserName + ' X ' + ISNULL(um.Extension, 00) AS SentBy,
                           RequirementID = @RequirementID,
                           UM.RoleID,
                           IsAttachementExist = CASE
                                                    WHEN (
                                                             SELECT COUNT(1)
                                                             FROM EmailToCandidateAttachment ESAT WITH (NOLOCK)
                                                             WHERE ESAT.EmailToCandidateID = etc.EmailToCandidateID
                                                         ) > 0
                                                    THEN 1
                                                    ELSE 0
                                                END
                    FROM ArchiveDBData.Sourcepros.EmailToCandidate etc WITH (nolock)
                        LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailToCandidateTxn ETXN WITH (nolock)
                            ON ETXN.EmailToCandidateID = etc.EmailToCandidateID
                        LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailToCandidateReadFlag ERF WITH (nolock)
                            ON ETXN.EmailToCandidateTxnID = ERF.EmailToCandidateTxnID
                        LEFT OUTER JOIN CandidateMaster cm WITH (nolock)
                            ON cm.CandidateID = ETXN.CandidateID
                        INNER JOIN UserMaster UM WITH (NOLOCK)
                            ON UM.UserID = etc.UserID
                    WHERE etc.RequirementID = @RequirementID
                      --AND UM.RoleID = 23
                      AND etc.CompanyID = @ComapnyID
                      AND (
                            (@SearchString <> '""'
                                AND (
                                    etc.EmailSubject LIKE '%' + @SearchString + '%'
                                    OR etc.EmailBody LIKE '%' + @SearchString + '%'
                                    OR etc.EmailTo LIKE '%' + @SearchString + '%'
                                    OR CM.FirstName LIKE '%' + @SearchString + '%'
                                )
                            )
                            OR
                            (
                                (@SearchString = '""')
                                AND (1 = 1)
                            )
                      )
                      AND (
                            (@PermissionID = 0
                                AND NOT EXISTS (
                                    SELECT 1
                                    FROM CandidateRangamworksTxn cr WITH (NOLOCK)
                                    WHERE cr.CompanyID = ETXN.CompanyID
                                      AND Cr.CandidateID = ETXN.CandidateID
                                )
                            )
                            OR
                            (@PermissionID > 0
                                AND EXISTS (
                                    SELECT 1
                                    FROM CandidateRangamworksTxn cr WITH (NOLOCK)
                                    WHERE cr.CompanyID = ETXN.CompanyID
                                      AND Cr.CandidateID = ETXN.CandidateID
                                )
                            )
                      )
                ) A
                ORDER BY a.EmailToCandidateID DESC
                OFFSET @FirstRec ROWS
                FETCH NEXT @PageSize ROWS ONLY;
            END;
            ELSE
            BEGIN
                SELECT ETC.EmailToCandidateID,
                       ETC.EmailTo,
                       ETC1.EmailSubject,
                       ETC1.EmailBody,
                       EmailReadDate,
                       FORMAT(etc1.EmailSentDate, 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate,
                       CandidateID,
                       CandidateName,
                       UM.DisplayUserName + ' X ' + ISNULL(um.Extension, 00) AS SentBy,
                       RequirementID,
                       UM.RoleID,
                       IsAttachementExist = CASE
                                                WHEN (
                                                         SELECT COUNT(1)
                                                         FROM EmailToCandidateAttachment ESAT WITH (NOLOCK)
                                                         WHERE ESAT.EmailToCandidateID = etc.EmailToCandidateID
                                                     ) > 0
                                                THEN 1
                                                ELSE 0
                                            END,
                       COUNT(1) OVER () AS TotalCount
                FROM #TEMPReq ETC
                    LEFT JOIN EmailToCandidate ETC1 WITH (nolock)
                        ON ETC1.EmailToCandidateID = ETC.EmailToCandidateID
                    LEFT OUTER JOIN UserMaster UM WITH (NOLOCK)
                        ON UM.UserID = etc1.UserID
                WHERE --UM.RoleID = 23 AND
                (
                    (@SearchString <> '""'
                        AND (
                            (
                                EXISTS
                                (
                                    SELECT 1
                                    FROM vw_CandidateBasicSearch CM WITH (NOLOCK)
                                    WHERE ETC.CandidateID = CM.CandidateID
                                      AND CONTAINS((CM.FirstName, CM.LastName, CM.Email, CM.Mobile), @SearchString)
                                )
                            )
                            OR
                            (CONTAINS((etc1.EmailSubject, etc1.EmailBody, etc1.EmailTo), @SearchString))
                        )
                    )
                    OR
                    (@SearchString = '""' AND 1 = 1)
                )
                ORDER BY etc1.EmailToCandidateID DESC
                OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY;
            END;
        END;
        ELSE
        BEGIN
            IF (@IsRangamCares = 1)
            BEGIN
                IF (@IsArchived = 1)
                BEGIN
                    --Select 'asdgashgdjsad'
                    SELECT *,
                           COUNT(1) OVER () AS TotalCount
                    FROM
                    (
                        SELECT ETC.EmailToCandidateID,
                               ETC.EmailTo,
                               ETC1.EmailSubject,
                               ETC1.EmailBody,
                               EmailReadDate,
                               FORMAT(etc1.EmailSentDate, 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate,
                               CandidateID,
                               CandidateName,
                               UM.DisplayUserName + ' X ' + ISNULL(um.Extension, 00) AS SentBy,
                               RequirementID,
                               UM.RoleID,
                               IsAttachementExist = CASE
                                                        WHEN (
                                                                 SELECT COUNT(1)
                                                                 FROM EmailToCandidateAttachment ESAT WITH (NOLOCK)
                                                                 WHERE ESAT.EmailToCandidateID = etc.EmailToCandidateID
                                                             ) > 0
                                                        THEN 1
                                                        ELSE 0
                                                    END
                        FROM #TEMPReq ETC
                            LEFT JOIN EmailToCandidate ETC1 WITH (nolock)
                                ON ETC1.EmailToCandidateID = ETC.EmailToCandidateID
                            LEFT OUTER JOIN UserMaster UM WITH (NOLOCK)
                                ON UM.UserID = etc1.UserID
                        WHERE (
                              (@SearchString <> '""'
                                  AND (
                                      (
                                          EXISTS
                                          (
                                              SELECT 1
                                              FROM vw_CandidateBasicSearch CM WITH (NOLOCK)
                                              WHERE ETC.CandidateID = CM.CandidateID
                                                AND CONTAINS((CM.FirstName, CM.LastName, CM.Email, CM.Mobile), @SearchString)
                                          )
                                      )
                                      OR
                                      (CONTAINS((etc1.EmailSubject, etc1.EmailBody, etc1.EmailTo), @SearchString))
                                  )
                              )
                              OR
                              (@SearchString = '""' AND 1 = 1)
                          )

                        UNION ALL

                        SELECT etc.EmailToCandidateID,
                               EmailTo = ISNULL(CM.Email, etc.EmailTo),
                               etc.EmailSubject,
                               etc.EmailBody,
                               FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate,
                               FORMAT(etc.EmailSentDate, 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate,
                               ETXN.CandidateID,
                               CandidateName = (ISNULL(cm.FirstName, '') + '' + ISNULL(cm.LastName, '')),
                               UM.DisplayUserName + ' X ' + ISNULL(um.Extension, 00) AS SentBy,
                               RequirementID = @RequirementID,
                               UM.RoleID,
                               IsAttachementExist = CASE
                                                        WHEN (
                                                                 SELECT COUNT(1)
                                                                 FROM EmailToCandidateAttachment ESAT WITH (NOLOCK)
                                                                 WHERE ESAT.EmailToCandidateID = etc.EmailToCandidateID
                                                             ) > 0
                                                        THEN 1
                                                        ELSE 0
                                                    END
                        FROM ArchiveDBData.Sourcepros.EmailToCandidate etc WITH (nolock)
                            LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailToCandidateTxn ETXN WITH (nolock)
                                ON ETXN.EmailToCandidateID = etc.EmailToCandidateID
                            LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailToCandidateReadFlag ERF WITH (nolock)
                                ON ETXN.EmailToCandidateTxnID = ERF.EmailToCandidateTxnID
                            LEFT OUTER JOIN CandidateMaster cm WITH (nolock)
                                ON cm.CandidateID = ETXN.CandidateID
                            INNER JOIN UserMaster UM WITH (NOLOCK)
                                ON UM.UserID = etc.UserID
                        WHERE etc.RequirementID = @RequirementID
                          AND etc.CompanyID = @ComapnyID
                          AND (
                                (@SearchString <> '""'
                                    AND (
                                        etc.EmailSubject LIKE '%' + @SearchString + '%'
                                        OR etc.EmailBody LIKE '%' + @SearchString + '%'
                                        OR etc.EmailTo LIKE '%' + @SearchString + '%'
                                        OR CM.FirstName LIKE '%' + @SearchString + '%'
                                    )
                                )
                                OR
                                (
                                    (@SearchString = '""')
                                    AND (1 = 1)
                                )
                              )
                          AND (
                                (@PermissionID = 0
                                    AND NOT EXISTS (
                                        SELECT 1
                                        FROM CandidateRangamworksTxn cr WITH (NOLOCK)
                                        WHERE cr.CompanyID = ETXN.CompanyID
                                          AND Cr.CandidateID = ETXN.CandidateID
                                    )
                                )
                                OR
                                (@PermissionID > 0
                                    AND EXISTS (
                                        SELECT 1
                                        FROM CandidateRangamworksTxn cr WITH (NOLOCK)
                                        WHERE cr.CompanyID = ETXN.CompanyID
                                          AND Cr.CandidateID = ETXN.CandidateID
                                    )
                                )
                              )
                    ) a
                    ORDER BY a.EmailToCandidateID DESC
                    OFFSET @FirstRec ROWS
                    FETCH NEXT @PageSize ROWS ONLY;
                END;
                ELSE
                BEGIN
                    SELECT ETC.EmailToCandidateID,
                           ETC.EmailTo,
                           ETC1.EmailSubject,
                           ETC1.EmailBody,
                           EmailReadDate,
                           FORMAT(etc1.EmailSentDate, 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate,
                           CandidateID,
                           CandidateName,
                           UM.DisplayUserName + ' X ' + ISNULL(um.Extension, 00) AS SentBy,
                           RequirementID,
                           UM.RoleID,
                           IsAttachementExist = CASE
                                                    WHEN (
                                                             SELECT COUNT(1)
                                                             FROM EmailToCandidateAttachment ESAT WITH (NOLOCK)
                                                             WHERE ESAT.EmailToCandidateID = etc.EmailToCandidateID
                                                         ) > 0
                                                    THEN 1
                                                    ELSE 0
                                                END,
                           COUNT(1) OVER () AS TotalCount
                    FROM #TEMPReq ETC
                        LEFT JOIN EmailToCandidate ETC1 WITH (nolock)
                            ON ETC1.EmailToCandidateID = ETC.EmailToCandidateID
                        LEFT OUTER JOIN UserMaster UM WITH (NOLOCK)
                            ON UM.UserID = etc1.UserID
                    WHERE (
                          (@SearchString <> '""'
                              AND (
                                  (
                                      EXISTS
                                      (
                                          SELECT 1
                                          FROM vw_CandidateBasicSearch CM WITH (NOLOCK)
                                          WHERE ETC.CandidateID = CM.CandidateID
                                            AND CONTAINS((CM.FirstName, CM.LastName, CM.Email, CM.Mobile), @SearchString)
                                      )
                                  )
                                  OR
                                  (CONTAINS((etc1.EmailSubject, etc1.EmailBody, etc1.EmailTo), @SearchString))
                              )
                          )
                          OR
                          (@SearchString = '""' AND 1 = 1)
                      )
                    ORDER BY ETC1.EmailToCandidateID DESC
                    OFFSET @FirstRec ROWS
                    FETCH NEXT @PageSize ROWS ONLY;
                END
            END
            ELSE
            BEGIN
                IF (@IsArchived = 1)
                BEGIN
                    SELECT *,
                           COUNT(1) OVER () AS TotalCount
                    FROM
                    (
                        SELECT ETC.EmailToCandidateID,
                               ETC.EmailTo,
                               ETC1.EmailSubject,
                               ETC1.EmailBody,
                               EmailReadDate,
                               FORMAT(etc1.EmailSentDate, 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate,
                               CandidateID,
                               CandidateName,
                               UM.DisplayUserName + ' X ' + ISNULL(um.Extension, 00) AS SentBy,
                               RequirementID,
                               UM.RoleID,
                               IsAttachementExist = CASE
                                                        WHEN (
                                                                 SELECT COUNT(1)
                                                                 FROM EmailToCandidateAttachment ESAT WITH (NOLOCK)
                                                                 WHERE ESAT.EmailToCandidateID = etc.EmailToCandidateID
                                                             ) > 0
                                                        THEN 1
                                                        ELSE 0
                                                    END
                        FROM #TEMPReq ETC
                            LEFT JOIN EmailToCandidate ETC1 WITH (nolock)
                                ON ETC1.EmailToCandidateID = ETC.EmailToCandidateID
                            LEFT OUTER JOIN UserMaster UM WITH (NOLOCK)
                                ON UM.UserID = etc1.UserID
                        WHERE UM.UserID <> 23
                          AND (
                                (@SearchString <> '""'
                                    AND (
                                        (
                                            EXISTS
                                            (
                                                SELECT 1
                                                FROM vw_CandidateBasicSearch CM WITH (NOLOCK)
                                                WHERE ETC.CandidateID = CM.CandidateID
                                                  AND CONTAINS((CM.FirstName, CM.LastName, CM.Email, CM.Mobile), @SearchString)
                                            )
                                        )
                                        OR
                                        (CONTAINS((etc1.EmailSubject, etc1.EmailBody, etc1.EmailTo), @SearchString))
                                    )
                                )
                                OR
                                (@SearchString = '""' AND 1 = 1)
                            )

                        UNION ALL

                        SELECT etc.EmailToCandidateID,
                               EmailTo = ISNULL(CM.Email, etc.EmailTo),
                               etc.EmailSubject,
                               etc.EmailBody,
                               FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate,
                               FORMAT(etc.EmailSentDate, 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate,
                               ETXN.CandidateID,
                               CandidateName = (ISNULL(cm.FirstName, '') + '' + ISNULL(cm.LastName, '')),
                               UM.DisplayUserName + ' X ' + ISNULL(um.Extension, 00) AS SentBy,
                               RequirementID = @RequirementID,
                               UM.RoleID,
                               IsAttachementExist = CASE
                                                        WHEN (
                                                                 SELECT COUNT(1)
                                                                 FROM EmailToCandidateAttachment ESAT WITH (NOLOCK)
                                                                 WHERE ESAT.EmailToCandidateID = etc.EmailToCandidateID
                                                             ) > 0
                                                        THEN 1
                                                        ELSE 0
                                                    END
                        FROM ArchiveDBData.Sourcepros.EmailToCandidate etc WITH (nolock)
                            LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailToCandidateTxn ETXN WITH (nolock)
                                ON ETXN.EmailToCandidateID = etc.EmailToCandidateID
                            LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailToCandidateReadFlag ERF WITH (nolock)
                                ON ETXN.EmailToCandidateTxnID = ERF.EmailToCandidateTxnID
                            LEFT OUTER JOIN CandidateMaster cm WITH (nolock)
                                ON cm.CandidateID = ETXN.CandidateID
                            INNER JOIN UserMaster UM WITH (NOLOCK)
                                ON UM.UserID = etc.UserID
                        WHERE etc.RequirementID = @RequirementID
                          AND UM.RoleID <> 23
                          AND etc.CompanyID = @ComapnyID
                          AND (
                                (@SearchString <> '""'
                                    AND (
                                        etc.EmailSubject LIKE '%' + @SearchString + '%'
                                        OR etc.EmailBody LIKE '%' + @SearchString + '%'
                                        OR etc.EmailTo LIKE '%' + @SearchString + '%'
                                        OR CM.FirstName LIKE '%' + @SearchString + '%'
                                    )
                                )
                                OR
                                (
                                    (@SearchString = '""')
                                    AND (1 = 1)
                                )
                              )
                          AND (
                                (@PermissionID = 0
                                    AND NOT EXISTS (
                                        SELECT 1
                                        FROM CandidateRangamworksTxn cr WITH (NOLOCK)
                                        WHERE cr.CompanyID = ETXN.CompanyID
                                          AND Cr.CandidateID = ETXN.CandidateID
                                    )
                                )
                                OR
                                (@PermissionID > 0
                                    AND EXISTS (
                                        SELECT 1
                                        FROM CandidateRangamworksTxn cr WITH (NOLOCK)
                                        WHERE cr.CompanyID = ETXN.CompanyID
                                          AND Cr.CandidateID = ETXN.CandidateID
                                    )
                                )
                              )
                    ) a
                    ORDER BY a.EmailToCandidateID DESC
                    OFFSET @FirstRec ROWS
                    FETCH NEXT @PageSize ROWS ONLY;
                END;
                ELSE
                BEGIN
                    SELECT ETC.EmailToCandidateID,
                           ETC.EmailTo,
                           ETC1.EmailSubject,
                           ETC1.EmailBody,
                           EmailReadDate,
                           FORMAT(etc1.EmailSentDate, 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate,
                           CandidateID,
                           CandidateName,
                           UM.DisplayUserName + ' X ' + ISNULL(um.Extension, 00) AS SentBy,
                           RequirementID,
                           UM.RoleID,
                           IsAttachementExist = CASE
                                                    WHEN (
                                                             SELECT COUNT(1)
                                                             FROM EmailToCandidateAttachment ESAT WITH (NOLOCK)
                                                             WHERE ESAT.EmailToCandidateID = etc.EmailToCandidateID
                                                         ) > 0
                                                    THEN 1
                                                    ELSE 0
                                                END,
                           COUNT(1) OVER () AS TotalCount
                    FROM #TEMPReq ETC
                        LEFT JOIN EmailToCandidate ETC1 WITH (nolock)
                            ON ETC1.EmailToCandidateID = ETC.EmailToCandidateID
                        LEFT OUTER JOIN UserMaster UM WITH (NOLOCK)
                            ON UM.UserID = etc1.UserID
                    WHERE UM.UserID <> 23
                      AND (
                            (@SearchString <> '""'
                                AND (
                                    (
                                        EXISTS
                                        (
                                            SELECT 1
                                            FROM vw_CandidateBasicSearch CM WITH (NOLOCK)
                                            WHERE ETC.CandidateID = CM.CandidateID
                                              AND CONTAINS((CM.FirstName, CM.LastName, CM.Email, CM.Mobile), @SearchString)
                                        )
                                    )
                                    OR
                                    (CONTAINS((etc1.EmailSubject, etc1.EmailBody, etc1.EmailTo), @SearchString))
                                )
                            )
                            OR
                            (@SearchString = '""' AND 1 = 1)
                          )
                    ORDER BY etc1.EmailToCandidateID DESC
                    OFFSET @FirstRec ROWS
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

