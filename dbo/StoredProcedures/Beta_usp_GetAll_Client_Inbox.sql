
CREATE PROCEDURE [Beta_usp_GetAll_Client_Inbox]

/*  
 Author  : Haresh Kyada
 Updated ON : 19/08/2015  
 Description : Filter the Email  
 
DECLARE 
*/

@PageNo         INT            = 1,
@PageSize       INT            = 20,
@SearchText     NVARCHAR(2000) = '""',
@EmailFolderID  INT            = 43, 
/*-----------  46 = Delete, 43 = Inbox, 44 = Archive, 21 = Delivery Failure */
@CompanyID      INT            = 1,
@FromEmailID    INT            = 0, 
@UserID			 INT		   = 0,
@IsArchive      BIT            = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @FirstRec INT, @cnt INT = 1, @IsRangamcares INT  = 0 ;
             SELECT @FirstRec = ((@PageNo - 1) * @PageSize);

			 
			DECLARE @Inhouse INT =0
			DECLARE @InHouseClientID INT=110
		
			SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK) 
			inner join UserPermission UM WITH(NOLOCK)
			ON UM.PermissionID=P.PermissionID 
			WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@UserID

             /*---- If  @SearchInFolder = 2, then means consider all folders and else @SearchInFolder = 1 that means consider current passing folderID, Or if passed folderid is null or 0 so consider it is inboxID (43).*/
			 IF @FromEmailID IN(43,48)
				BEGIN
					SET @FromEmailID=0
				END

             
             IF(@SearchText = '' OR @SearchText IS NULL)
                 BEGIN
                     SET @SearchText = '""';
                 END;
             
             IF OBJECT_ID('tempdb..#BaseResult') IS NOT NULL
                 BEGIN
                     DROP TABLE #BaseResult;
                 END;
             IF OBJECT_ID('tempdb..#FinalResult') IS NOT NULL
                 BEGIN
                     DROP TABLE #FinalResult;
                 END;
             CREATE TABLE #BaseResult(ID INT, EmailReceiveFromSvcID INT);
             CREATE TABLE #FinalResult(ID INT,EmailReceiveFromSvcID INT);
			 
			IF @IsArchive = 0
				BEGIN
				  --Select 'Block  in @IsArchive = 0'
					INSERT INTO #BaseResult
                    SELECT 1 AS ID,
                           ERM.EmailReceiveFromSvcID
                    FROM EmailReceiveFromSvcMaster erm WITH (NOLOCK)
                         LEFT JOIN EmailReceiveFromSvcRequirement ERSR WITH (NOLOCK) ON ERSR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                         LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = ERSR.RequirementID
                    WHERE ERM.CompanyID = @CompanyID
                        AND ((@FromEmailID=0 AND erm.FromEmailID IN(select FromEmailID FROM ClientFromEmailTxn WITH(NOLOCK)))
							 OR (@FromEmailID >0 AND erm.FromEmailID=@fromEmailID))
							
				END
			ELSE
				BEGIN
					INSERT INTO #BaseResult
                    SELECT 1 AS ID,
                           ERM.EmailReceiveFromSvcID
                    FROM EmailReceiveFromSvcMaster erm WITH (NOLOCK)
                         LEFT JOIN EmailReceiveFromSvcRequirement ERSR WITH (NOLOCK) ON ERSR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                         LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = ERSR.RequirementID
                    WHERE ERM.CompanyID = @CompanyID
                        AND ((@FromEmailID=0 AND erm.FromEmailID IN(select FromEmailID FROM ClientFromEmailTxn WITH(NOLOCK)))
							 OR (@FromEmailID >0 AND erm.FromEmailID=@fromEmailID))				
				UNION 				
					SELECT 1 AS ID,
                           ERM.EmailReceiveFromSvcID
                    FROM [ArchiveDBData].Sourcepros.EmailReceiveFromSvcMaster erm WITH (NOLOCK)
                         LEFT JOIN [ArchiveDBData].Sourcepros.EmailReceiveFromSvcRequirement ERSR WITH (NOLOCK) ON ERSR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                         LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = ERSR.RequirementID
                    WHERE NOT EXISTS(SELECT 1 FROM EmailReceiveFromSvcMaster WITH(NOLOCK) WHERE EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID)
						AND ERM.CompanyID = @CompanyID
                        AND ((@FromEmailID=0 AND erm.FromEmailID IN(select FromEmailID FROM ClientFromEmailTxn WITH(NOLOCK)))
							 OR (@FromEmailID >0 AND erm.FromEmailID=@fromEmailID))
				END


             --Select @EmailFolderID as EmailFolderID, @FromEmailID as FromEmailID, * FROM #BaseResult where EmailReceiveFromSvcID =  1983736

				INSERT INTO #FinalResult
                SELECT ID,EmailReceiveFromSvcID
                FROM #BaseResult;

           IF(@SearchText <> '""')
				BEGIN
			         INSERT INTO #FinalResult
                        SELECT 2 AS ID,erm.EmailReceiveFromSvcID
                        FROM EmailReceiveFromSvcMaster erm WITH (NOLOCK)
                        WHERE((@SearchText <> '""'
							AND CONTAINS((EmailFrom,EmailBody,EmailSubject), @SearchText)) OR (@SearchText = '""' AND 1 = 1)) 
							AND EXISTS (SELECT 1 FROM #BaseResult WHERE EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID )						  
						UNION
						SELECT 2 AS ID,erm.EmailReceiveFromSvcID
						FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster erm WITH (NOLOCK)
						WHERE((@SearchText <> '""' AND CONTAINS((EmailFrom, EmailBody,EmailSubject), @SearchText)) OR (@SearchText = '""' AND 1 = 1))
                              AND EXISTS (SELECT 1 FROM #BaseResult WHERE EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID)
							  AND ((@IsArchive = 1 AND 1=1) or (@IsArchive = 0 AND 1=2)) ;
						SET @cnt = @cnt + 1;
                 END

			 IF OBJECT_ID('tempdb..#EmailReceiveFromServerList') IS NOT NULL
				BEGIN
					DROP TABLE #EmailReceiveFromServerList
                END;

             WITH EmailReceiveFromSvcIDs
                  AS (SELECT ROW_NUMBER() OVER(PARTITION BY tt.EmailReceiveFromSvcID ORDER BY tt.EmailReceiveFromSvcID) RN,
                             tt.EmailReceiveFromSvcID
                      FROM #FinalResult tt
				  ),
                  EmailReceiveFromServerCount
                  AS (SELECT DISTINCT
                             T.EmailReceiveFromSvcID,
                             CASE
                                 WHEN EackF.AcknowledgeFlag = 1
                                 THEN 0
                                 ELSE 1
                             END AS UnreadCount,
                             CASE
                                 WHEN EST.EmailReceiveFromSvcID IS NOT NULL
                                 THEN 1
                                 ELSE 0
                             END AS ReplyCount,
                             ERM.EmailActualDate
                    FROM EmailReceiveFromSvcIDs T
                           INNER JOIN EmailReceiveFromSvcMaster ERM WITH (NOLOCK) ON t.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                           LEFT JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                           LEFT JOIN EmailSendReceiveTxn EST WITH (NOLOCK) ON EST.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
					  WHERE T.RN = @cnt
				UNION  
					SELECT DISTINCT
                             T.EmailReceiveFromSvcID,
                             CASE
                                 WHEN EackF.AcknowledgeFlag = 1
                                 THEN 0
                                 ELSE 1
                             END AS UnreadCount,
                             CASE
                                 WHEN EST.EmailReceiveFromSvcID IS NOT NULL
                                 THEN 1
                                 ELSE 0
                             END AS ReplyCount,
                             ERM.EmailActualDate
                    FROM EmailReceiveFromSvcIDs T
                           INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster ERM WITH (NOLOCK) ON t.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                           LEFT JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                           LEFT JOIN ArchiveDBData.Sourcepros.EmailSendReceiveTxn EST WITH (NOLOCK) ON EST.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
					  WHERE T.RN = @cnt
					   AND ((@IsArchive = 1 AND 1=1) or (@IsArchive = 0 AND 1=2))  

					  )
					  --,EmailReceiveFromServerList AS (
			   SELECT EmailReceiveFromSvcID,
                             COUNT(1) OVER() AS TotalCount,
                             SUM(UnreadCount) OVER() AS UnreadCount,
                             SUM(ReplyCount) OVER() AS ReplyCount
					    INTO #EmailReceiveFromServerList
                      FROM EmailReceiveFromServerCount
                      ORDER BY EmailActualDate DESC
                      OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY 
				  ---)


                  SELECT ERM.EmailReceiveFromSvcID,
                         ERM.EmailFrom,
                         EmailSubject,
                         FORMAT(EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
                         ERM.EmailFolderID,
                         ERM.FromEmailID,
                         CandidateName = ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), ''),
                         RM.RequirementCode,
                         AcknowledgeFlag =
                  (
                      SELECT TOP 1 ISNULL(EackF.AcknowledgeFlag, 0)
                      FROM EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK)
                      WHERE EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                      ORDER BY EackF.EmailReceiveFromSvcACKFlagID DESC
                  ),
                         EmailStatusID =
                  (
                      SELECT TOP 1 EST.EmailStatusID
                      FROM EmailSendReceiveTxn EST WITH (NOLOCK)
                      WHERE EST.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                      ORDER BY EmailSendReceiveTxnID DESC
                  ),
                         CM.CandidateID,
                         ERR.RequirementID,
                         ERM.EmailActualDate,
                         IsReply = (CASE
                                        WHEN EXISTS
                                   (
                                       SELECT 1
                                       FROM EmailSendReceiveTxn EST WITH (NOLOCK)
                                       WHERE EST.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                   )
                                        THEN 1
                                        ELSE 0
                                    END),
                         TotalCount,
                         IsAttachementExist = CASE
                                                  WHEN
                  (
                      SELECT COUNT(1)
                      FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
                      WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                  ) > 0
                                                  THEN 1
                                                  ELSE 0
                                              END,
                         UnreadCount,
                         ReplyCount
                  FROM #EmailReceiveFromServerList T
                       INNER JOIN EmailReceiveFromSvcMaster ERM WITH (NOLOCK) ON ERM.EmailReceiveFromSvcID = T.EmailReceiveFromSvcID
                       LEFT OUTER JOIN EmailReceiveFromSvcCandidate ERC WITH (NOLOCK) ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                       LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
					    LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID=ERR.RequirementID
                       LEFT OUTER JOIN CandidateMaster CM WITH (NOLOCK) ON ERC.CandidateID = CM.CandidateID
                  --ORDER BY ERM.EmailActualDate DESC
			
			UNION 

			SELECT ERM.EmailReceiveFromSvcID,
                         ERM.EmailFrom,
                         EmailSubject,
                         FORMAT(EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
                         ERM.EmailFolderID,
                         ERM.FromEmailID,
                         CandidateName = ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), ''),
                         RM.RequirementCode,
                         AcknowledgeFlag =
                  (
                      SELECT TOP 1 ISNULL(EackF.AcknowledgeFlag, 0)
                      FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK)
                      WHERE EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                      ORDER BY EackF.EmailReceiveFromSvcACKFlagID DESC
                  ),
                         EmailStatusID =
                  (
                      SELECT TOP 1 EST.EmailStatusID
                      FROM ArchiveDBData.Sourcepros.EmailSendReceiveTxn EST WITH (NOLOCK)
                      WHERE EST.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                      ORDER BY EmailSendReceiveTxnID DESC
                  ),
                         CM.CandidateID,
                         ERR.RequirementID,
                         ERM.EmailActualDate,
                         IsReply = (CASE
                                        WHEN EXISTS
                                   (
                                       SELECT 1
                                       FROM ArchiveDBData.Sourcepros.EmailSendReceiveTxn EST WITH (NOLOCK)
                                       WHERE EST.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                                   )
                                        THEN 1
                                        ELSE 0
                                    END),
                         TotalCount,
                         IsAttachementExist = CASE
                                                  WHEN
                  (
                      SELECT COUNT(1)
                      FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
                      WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                  ) > 0
                                                  THEN 1
                                                  ELSE 0
                                              END,
                         UnreadCount,
                         ReplyCount
                  FROM #EmailReceiveFromServerList T
                       INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster ERM WITH (NOLOCK) ON ERM.EmailReceiveFromSvcID = T.EmailReceiveFromSvcID
                       LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcCandidate ERC WITH (NOLOCK) ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
                       LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK) ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
					    LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID=ERR.RequirementID
                       LEFT OUTER JOIN CandidateMaster CM WITH (NOLOCK) ON ERC.CandidateID = CM.CandidateID
				   WHERE ((@IsArchive = 1 AND 1=1) or (@IsArchive = 0 AND 1=2))  
                  ORDER BY ERM.EmailActualDate DESC


			    
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

