
CREATE PROCEDURE [dbo].[Beta_usp_Email_Client_Outbox]  

/*  
 Author			: Haresh Kyada
 Date ON		: 03/21/2022
 
 */
--DECLARE 
@PageNo       INT            = 1,
@PageSize     INT            = 20,
@FromEmailID  INT            = NULL,
@SearchString NVARCHAR(2000) = '',
@isArchive    BIT            = 0,
@CompanyID    TINYINT        = 1
AS
    BEGIN
        BEGIN TRY
            SET NOCOUNT ON;
			
		
            DECLARE @FirstRec INT, @SCNT INT= 1
            SELECT @FirstRec = (@PageNo - 1) * @PageSize;
            IF OBJECT_ID('tempdb..#SearchEmailSend') IS NOT NULL
                BEGIN
                    DROP TABLE #SearchEmailSend;
                END;
            IF OBJECT_ID('tempdb..#FinalResult') IS NOT NULL
				BEGIN
                    DROP TABLE #FinalResult;
                END;
            CREATE TABLE #SearchEmailSend(ID INT,EmailToCandidateID INT);
            CREATE TABLE #FinalResult(ID INT,EmailToCandidateID INT);
            IF(@SearchString = '' OR @SearchString IS NULL)
				BEGIN
					SET @SearchString = '""';
                END;
			
            IF(@isArchive = 0)
				BEGIN
					INSERT INTO #SearchEmailSend
                    SELECT 1 AS ID,EmailToCandidateID
                    FROM EmailToCandidate EC WITH (NOLOCK)
                         LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON EC.RequirementID = RM.RequirementID
                    WHERE EC.CompanyID = @CompanyID
                        AND ((@FromEmailID=0 AND EC.FromEmailID IN(select FromEmailID FROM ClientFromEmailTxn WITH(NOLOCK)))
							 OR (@FromEmailID >0 AND EC.FromEmailID=@fromEmailID))
				END
			ELSE
				BEGIN
					INSERT INTO #SearchEmailSend
                    SELECT 1 AS ID,EmailToCandidateID
                    FROM EmailToCandidate EC WITH (NOLOCK)
                         LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON EC.RequirementID = RM.RequirementID
                     WHERE EC.CompanyID = @CompanyID
                        AND ((@FromEmailID=0 AND EC.FromEmailID IN(select FromEmailID FROM ClientFromEmailTxn WITH(NOLOCK)))
							 OR (@FromEmailID >0 AND EC.FromEmailID=@fromEmailID))
					UNION ALL
					SELECT 1 AS ID,EmailToCandidateID
                    FROM [ArchiveDBData].Sourcepros.EmailToCandidate EC WITH (NOLOCK)
                         LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON EC.RequirementID = RM.RequirementID
                    WHERE EC.CompanyID = @CompanyID
                        AND ((@FromEmailID=0 AND EC.FromEmailID IN(select FromEmailID FROM ClientFromEmailTxn WITH(NOLOCK)))
							 OR (@FromEmailID >0 AND EC.FromEmailID=@fromEmailID))

				END

			INSERT INTO #FinalResult
            SELECT ID,EmailToCandidateID
			FROM #SearchEmailSend;

            IF(@SearchString <> '""')
				BEGIN
                     INSERT INTO #FinalResult
                     SELECT 2 AS ID,EmailToCandidateID
					 FROM EmailToCandidate EC WITH (NOLOCK)
                     LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON EC.RequirementID = RM.RequirementID
                     WHERE((@SearchString <> '""' AND (CONTAINS((EmailBody, emailsubject, emailto), @SearchString)
						OR CONTAINS((RM.RequirementCode), @SearchString))) OR (@SearchString = '""' AND 1 = 1))
                     AND EXISTS(SELECT 1 FROM #SearchEmailSend WHERE EmailToCandidateID = Ec.EmailToCandidateID)
					UNION
					SELECT 2 AS ID,EmailToCandidateID
					FROM ArchiveDBData.Sourcepros.EmailToCandidate EC WITH (NOLOCK)
					LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON EC.RequirementID = RM.RequirementID
					WHERE((@SearchString <> '""' AND ( EmailBody like @SearchString OR emailsubject like @SearchString OR CONTAINS((RM.RequirementCode), @SearchString)))
						OR (@SearchString = '""' AND 1 = 1))
					AND EXISTS ( SELECT 1 FROM #SearchEmailSend WHERE EmailToCandidateID = Ec.EmailToCandidateID )
					AND ((@isArchive = 1 AND 1=1) or (@isArchive = 0 AND 1=2)) ;
                    SET @SCNT = @SCNT + 1;
                 END;
             --Select * from #FinalResult
			;WITH CTE
                  AS (SELECT ROW_NUMBER() OVER(PARTITION BY EmailToCandidateID ORDER BY EmailToCandidateID) RN,
                             EmailToCandidateID
                  FROM #FinalResult)
                  SELECT EC.EmailToCandidateID,
                         EC.EmailTo,
                         EC.EmailSubject,
                         FEM.Email,  
                         EC.EmailSentDate,  
                         FORMAT(EC.EmailSentDate, 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate,
                         UM.DisplayUserName AS SentBy,
                         RM.RequirementCode,
                         RM.RequirementID,
                         COUNT(0) OVER() AS TotalCount,
                         IsAttachementExist = CASE WHEN ( SELECT COUNT(1)
								  FROM EmailToCandidateAttachment ESAT WITH (NOLOCK)
								  WHERE ESAT.EmailToCandidateID = EC.EmailToCandidateID
							   ) >= 1
                                                  THEN 1
                                                  ELSE 0
                                              END
                  FROM CTE
                       INNER JOIN EmailToCandidate EC WITH (NOLOCK) ON CTE.EmailToCandidateID = EC.EmailToCandidateID
                       INNER JOIN FromEmailMaster FEM WITH (NOLOCK) ON FEM.FromEmailID = EC.FromEmailID
                       INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = EC.UserID
                       LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = EC.RequirementID
                  WHERE CTE.RN = @SCNT
                        AND EC.CompanyID = @CompanyID
				UNION ALL
					SELECT EC.EmailToCandidateID,
                         EC.EmailTo,
                         EC.EmailSubject,
                         FEM.Email,  
                         EC.EmailSentDate  ,
                         FORMAT(EC.EmailSentDate, 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate,
                         UM.DisplayUserName AS SentBy,
                         RM.RequirementCode,
                         RM.RequirementID,
                         COUNT(0) OVER() AS TotalCount,
                         IsAttachementExist = CASE
                                                  WHEN
										    (
											   SELECT COUNT(1)
											   FROM EmailToCandidateAttachment ESAT WITH (NOLOCK)
											   WHERE ESAT.EmailToCandidateID = EC.EmailToCandidateID
										    ) >= 1
                                                  THEN 1
                                                  ELSE 0
                                              END
                  FROM CTE
                       INNER JOIN ArchiveDBData.Sourcepros.EmailToCandidate EC WITH (NOLOCK) ON CTE.EmailToCandidateID = EC.EmailToCandidateID
                       INNER JOIN FromEmailMaster FEM WITH (NOLOCK) ON FEM.FromEmailID = EC.FromEmailID
                       INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = EC.UserID
                       LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = EC.RequirementID
                  WHERE CTE.RN = @SCNT
                    AND EC.CompanyID = @CompanyID
				    AND ((@isArchive = 1 AND 1=1) or (@isArchive = 0 AND 1=2))  
					ORDER BY EC.EmailSentDate DESC
					OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY
					OPTION(RECOMPILE);				
					
					SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

