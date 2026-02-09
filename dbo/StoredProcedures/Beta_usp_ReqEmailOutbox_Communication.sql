CREATE PROCEDURE [Beta_usp_ReqEmailOutbox_Communication] 
/*
	Author		:	Sweta rana 
	Created date:	20-11-20189
	Description	:	Requirement 
					Change Added etension in sentby -nikita
 	Parameters	:	EXEC	 [dbo].[Beta_usp_ReqEmailOutbox_Communication] 
						@IsRangamCares=1, 
						@PageNo  = 1,  
						@PageSize  = 20,
						@RequirementID = 46048,
						@IsArchived=1,
						@SearchString='',
						@ComapnyID=1,
						@RoleID=1
*/
--DECLARE 
			 @IsRangamCares bit= 1, 
			 @PageNo INT= 1, 
			 @PageSize INT= 20, 
			 @RequirementID INT= 0,--46050, 
			 @IsArchived bit= 1, 
			 @SearchString VARCHAR(100)= '""', 
			 @ComapnyID TINYINT= 1, 
			 @RoleID INT= 0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
		  DECLARE @FirstRec INT;
		  SELECT @FirstRec = (@PageNo - 1) * @PageSize;

		    IF(@SearchString IS NULL
			OR @SearchString = '')
			 BEGIN
				SET @SearchString = '""';
			 END;


		  IF(@RoleID = 23)
			 BEGIN
				IF(@IsArchived = 1)
				    BEGIN
					   SELECT *
					   FROM
					   (
						  SELECT etc.EmailToCandidateID,
							    EmailTo = isnull(CM.Email, etc.EmailTo),
							    etc.EmailSubject,
							    etc.EmailBody,
							    FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate,
							    FORMAT(etc.EmailSentDate, 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate,
							    ETXN.CandidateID,
							    CandidateName = (isnull(cm.FirstName, '')+' '+ISNULL(cm.LastName, '')),
							    Um.DisplayUserName+' X '+isnull(um.Extension, 00) AS SentBy,
							    RequirementID = @RequirementID,
							    UM.RoleID,
							    COUNT(1) OVER() AS TotalCount
						  FROM EmailToCandidate etc WITH (nolock)
							  LEFT OUTER JOIN EmailToCandidateTxn ETXN WITH (nolock) ON ETXN.EmailToCandidateID = etc.EmailToCandidateID
							  LEFT OUTER JOIN EmailToCandidateReadFlag ERF WITH (nolock) ON ETXN.EmailToCandidateTxnID = ERF.EmailToCandidateTxnID
							  LEFT OUTER JOIN CandidateMaster cm WITH (nolock) ON cm.CandidateID = ETXN.CandidateID
							  INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = etc.UserID
						  WHERE etc.RequirementID = @RequirementID
							   AND UM.RoleID = 23
							   AND etc.CompanyID = @ComapnyID
								AND ((@SearchString <> '""'
											 AND (contains((etc.EmailSubject, etc.EmailBody, etc.EmailTo),@SearchString))
											 OR (contains( (CM.FirstName, CM.LastName, CM.Email, CM.Mobile), @SearchString)))
											 OR 
											 (@SearchString = '""' and 1=1))

						  --UNION ALL
						  --SELECT etc.EmailToCandidateID,
							 --   EmailTo = isnull(CM.Email, etc.EmailTo),
							 --   etc.EmailSubject,
							 --   etc.EmailBody,
							 --   FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate,
							 --   FORMAT(etc.EmailSentDate, 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate,
							 --   ETXN.CandidateID,
							 --   CandidateName = (isnull(cm.FirstName, '')+''+ISNULL(cm.LastName, '')),
							 --   Um.DisplayUserName+' X '+isnull(um.Extension, 00) AS SentBy,
							 --   RequirementID = @RequirementID,
							 --   UM.RoleID,
							 --   COUNT(1) OVER() AS TotalCount
						  --FROM ArchiveDBData.Sourcepros.EmailToCandidate etc WITH (nolock)
							 -- LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailToCandidateTxn ETXN WITH (nolock) ON ETXN.EmailToCandidateID = etc.EmailToCandidateID
							 -- LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailToCandidateReadFlag ERF WITH (nolock) ON ETXN.EmailToCandidateTxnID = ERF.EmailToCandidateTxnID
							 -- LEFT OUTER JOIN CandidateMaster cm WITH (nolock) ON cm.CandidateID = ETXN.CandidateID
							 -- INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = etc.UserID
						  --WHERE etc.RequirementID = @RequirementID
							 --  AND UM.RoleID = 23
							 --  AND etc.CompanyID = @ComapnyID
							 --  AND ((@SearchString <> '""'
								--   AND (etc.EmailSubject LIKE '%'+@SearchString+'%'
								--    OR etc.EmailBody LIKE '%'+@SearchString+'%'
								--    OR etc.EmailTo LIKE '%'+@SearchString+'%'
								--    OR CM.FirstName LIKE '%'+@SearchString+'%'))
								--   OR ((@SearchString = '""')
								--	  AND (1 = 1)))

					   ) A
					   ORDER BY A.EmailToCandidateID DESC
					   OFFSET @FirstRec Rows  
								FETCH NEXT @PageSize ROWS ONLY;
				    END;
				ELSE
				    BEGIN
					   SELECT etc.EmailToCandidateID,
							EmailTo = isnull(CM.Email, etc.EmailTo),
							etc.EmailBody,
							etc.EmailSubject,
							FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate,
							FORMAT(etc.EmailSentDate, 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate,
							ETXN.CandidateID,
							CandidateName = (isnull(cm.FirstName, '')+' '+ISNULL(cm.LastName, '')),
							Um.DisplayUserName+' X '+isnull(um.Extension, 00) AS SentBy,
							UM.RoleID,
							RequirementID = @RequirementID,
							COUNT(1) OVER() AS TotalCount
					   FROM EmailToCandidate etc WITH (nolock)
						   LEFT OUTER JOIN EmailToCandidateTxn ETXN WITH (nolock) ON ETXN.EmailToCandidateID = etc.EmailToCandidateID
						   LEFT OUTER JOIN EmailToCandidateReadFlag ERF WITH (nolock) ON ETXN.EmailToCandidateTxnID = ERF.EmailToCandidateTxnID
						   LEFT OUTER JOIN CandidateMaster cm WITH (nolock) ON cm.CandidateID = ETXN.CandidateID
						   INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = etc.UserID
					   WHERE etc.RequirementID = @RequirementID
						    AND (((@SearchString <> '""')
								AND contains((etc.EmailSubject, etc.EmailBody, etc.EmailTo),@SearchString))
							    OR ((@SearchString = '""')
								   AND (1 = 1)))
						    AND etc.CompanyID = @ComapnyID
						    AND UM.RoleID = 23
					   ORDER BY etc.EmailToCandidateID DESC
					   OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY;
				    END;
			 END;
			 ELSE
				BEGIN
				IF(@IsRangamCares = 1)
				    BEGIN
					   IF(@IsArchived = 1)
						  BEGIN
							
							 SELECT *
							 FROM
							 (
								SELECT etc.EmailToCandidateID,
									  EmailTo = isnull(CM.Email, etc.EmailTo),
									  etc.EmailSubject,
									  etc.EmailBody,
									  FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate,
									  FORMAT(etc.EmailSentDate, 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate,
									  ETXN.CandidateID,
									  CandidateName = (isnull(cm.FirstName, '')+' '+ISNULL(cm.LastName, '')),
									  Um.DisplayUserName+' X '+isnull(um.Extension, 00) AS SentBy,
									  RequirementID = @RequirementID,
									  UM.RoleID,
									  COUNT(1) OVER() AS TotalCount
								FROM EmailToCandidate etc WITH (nolock)
									LEFT OUTER JOIN EmailToCandidateTxn ETXN WITH (nolock) ON ETXN.EmailToCandidateID = etc.EmailToCandidateID
									LEFT OUTER JOIN EmailToCandidateReadFlag ERF WITH (nolock) ON ETXN.EmailToCandidateTxnID = ERF.EmailToCandidateTxnID
									LEFT OUTER JOIN CandidateMaster cm WITH (nolock) ON cm.CandidateID = ETXN.CandidateID
									INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = etc.UserID
								WHERE etc.RequirementID = @RequirementID
									 --AND UM.RoleID <> 23
									 AND etc.CompanyID = @ComapnyID
									 AND ((@SearchString <> '""'
											 AND (contains((etc.EmailSubject, etc.EmailBody, etc.EmailTo),@SearchString))
											 OR (contains( (CM.FirstName, CM.LastName, CM.Email, CM.Mobile), @SearchString)))
											 OR 
											 (@SearchString = '""' and 1=1))

								--UNION ALL
								--SELECT etc.EmailToCandidateID,
								--	  EmailTo = isnull(CM.Email, etc.EmailTo),
								--	  etc.EmailSubject,
								--	  etc.EmailBody,
								--	  FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate,
								--	  FORMAT(etc.EmailSentDate, 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate,
								--	  ETXN.CandidateID,
								--	  CandidateName = (isnull(cm.FirstName, '')+''+ISNULL(cm.LastName, '')),
								--	  Um.DisplayUserName+' X '+isnull(um.Extension, 00) AS SentBy,
								--	  RequirementID = @RequirementID,
								--	  UM.RoleID,
								--	  COUNT(1) OVER() AS TotalCount
								--FROM ArchiveDBData.Sourcepros.EmailToCandidate etc WITH (nolock)
								--	LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailToCandidateTxn ETXN WITH (nolock) ON ETXN.EmailToCandidateID = etc.EmailToCandidateID
								--	LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailToCandidateReadFlag ERF WITH (nolock) ON ETXN.EmailToCandidateTxnID = ERF.EmailToCandidateTxnID
								--	LEFT OUTER JOIN CandidateMaster cm WITH (nolock) ON cm.CandidateID = ETXN.CandidateID
								--	INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = etc.UserID
								--WHERE etc.RequirementID = @RequirementID
								--	 --AND UM.RoleID <> 23
								--	 AND etc.CompanyID = @ComapnyID
								--	 AND ((@SearchString <> '""'
								--			AND (etc.EmailSubject LIKE '%'+@SearchString+'%'
								--			 OR etc.EmailBody LIKE '%'+@SearchString+'%'
								--			 OR etc.EmailTo LIKE '%'+@SearchString+'%'
								--			 OR CM.FirstName LIKE '%'+@SearchString+'%'))
								--			OR ((@SearchString = '""')
								--			    AND (1 = 1)))
												)a
												
							 ORDER BY a.EmailSentDate DESC
							 OFFSET @FirstRec Rows  
								FETCH NEXT @PageSize ROWS ONLY;
						  END;
						ELSE
						BEGIN
							SELECT etc.EmailToCandidateID,
									  EmailTo = isnull(CM.Email, etc.EmailTo),
									  etc.EmailSubject,
									  etc.EmailBody,
									  FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate,
									  FORMAT(etc.EmailSentDate, 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate,
									  ETXN.CandidateID,
									  CandidateName = (isnull(cm.FirstName, '')+' '+ISNULL(cm.LastName, '')),
									  Um.DisplayUserName+' X '+isnull(um.Extension, 00) AS SentBy,
									  RequirementID = @RequirementID,
									  UM.RoleID,
									  COUNT(1) OVER() AS TotalCount
								FROM EmailToCandidate etc WITH (nolock)
									LEFT OUTER JOIN EmailToCandidateTxn ETXN WITH (nolock) ON ETXN.EmailToCandidateID = etc.EmailToCandidateID
									LEFT OUTER JOIN EmailToCandidateReadFlag ERF WITH (nolock) ON ETXN.EmailToCandidateTxnID = ERF.EmailToCandidateTxnID
									LEFT OUTER JOIN CandidateMaster cm WITH (nolock) ON cm.CandidateID = ETXN.CandidateID
									INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = etc.UserID
								WHERE etc.RequirementID = @RequirementID
									 --AND UM.RoleID <> 23
									 AND etc.CompanyID = @ComapnyID
									 AND ((@SearchString <> '""'
											 AND (contains((etc.EmailSubject, etc.EmailBody, etc.EmailTo),@SearchString))
											 OR (contains( (CM.FirstName, CM.LastName, CM.Email, CM.Mobile), @SearchString)))
											 OR 
											 (@SearchString = '""' and 1=1))
						END;
					END
					ELSE
						BEGIN
						 IF(@IsArchived = 1)
							BEGIN
							
								 SELECT *
							 FROM
							 (
								SELECT etc.EmailToCandidateID,
									  EmailTo = isnull(CM.Email, etc.EmailTo),
									  etc.EmailSubject,
									  etc.EmailBody,
									  FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate,
									  FORMAT(etc.EmailSentDate, 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate,
									  ETXN.CandidateID,
									  CandidateName = (isnull(cm.FirstName, '')+' '+ISNULL(cm.LastName, '')),
									  Um.DisplayUserName+' X '+isnull(um.Extension, 00) AS SentBy,
									  RequirementID = @RequirementID,
									  UM.RoleID,
									  COUNT(1) OVER() AS TotalCount
								FROM EmailToCandidate etc WITH (nolock)
									LEFT OUTER JOIN EmailToCandidateTxn ETXN WITH (nolock) ON ETXN.EmailToCandidateID = etc.EmailToCandidateID
									LEFT OUTER JOIN EmailToCandidateReadFlag ERF WITH (nolock) ON ETXN.EmailToCandidateTxnID = ERF.EmailToCandidateTxnID
									LEFT OUTER JOIN CandidateMaster cm WITH (nolock) ON cm.CandidateID = ETXN.CandidateID
									INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = etc.UserID
								WHERE etc.RequirementID = @RequirementID
									 AND UM.RoleID <> 23
									 AND etc.CompanyID = @ComapnyID
									 AND ((@SearchString <> '""'
											 AND (contains((etc.EmailSubject, etc.EmailBody, etc.EmailTo),@SearchString))
											 OR (contains( (CM.FirstName, CM.LastName, CM.Email, CM.Mobile), @SearchString)))
											 OR 
											 (@SearchString = '""' and 1=1))

								--UNION ALL
								--SELECT etc.EmailToCandidateID,
								--	  EmailTo = isnull(CM.Email, etc.EmailTo),
								--	  etc.EmailSubject,
								--	  etc.EmailBody,
								--	  FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate,
								--	  FORMAT(etc.EmailSentDate, 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate,
								--	  ETXN.CandidateID,
								--	  CandidateName = (isnull(cm.FirstName, '')+''+ISNULL(cm.LastName, '')),
								--	  Um.DisplayUserName+' X '+isnull(um.Extension, 00) AS SentBy,
								--	  RequirementID = @RequirementID,
								--	  UM.RoleID,
								--	  COUNT(1) OVER() AS TotalCount
								--FROM ArchiveDBData.Sourcepros.EmailToCandidate etc WITH (nolock)
								--	LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailToCandidateTxn ETXN WITH (nolock) ON ETXN.EmailToCandidateID = etc.EmailToCandidateID
								--	LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailToCandidateReadFlag ERF WITH (nolock) ON ETXN.EmailToCandidateTxnID = ERF.EmailToCandidateTxnID
								--	LEFT OUTER JOIN CandidateMaster cm WITH (nolock) ON cm.CandidateID = ETXN.CandidateID
								--	INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = etc.UserID
								--WHERE etc.RequirementID = @RequirementID
								--	 AND UM.RoleID <> 23
								--	 AND etc.CompanyID = @ComapnyID
								--	 AND ((@SearchString <> '""'
								--			AND (etc.EmailSubject LIKE '%'+@SearchString+'%'
								--			 OR etc.EmailBody LIKE '%'+@SearchString+'%'
								--			 OR etc.EmailTo LIKE '%'+@SearchString+'%'
								--			 OR CM.FirstName LIKE '%'+@SearchString+'%'))
								--			OR ((@SearchString = '""')
								--			    AND (1 = 1)))
												)a
												
							 ORDER BY a.EmailSentDate DESC
							OFFSET @FirstRec Rows  
								FETCH NEXT @PageSize ROWS ONLY;

							-- OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY;
							END;
						ELSE
						BEGIN
							SELECT etc.EmailToCandidateID,
									  EmailTo = isnull(CM.Email, etc.EmailTo),
									  etc.EmailSubject,
									  etc.EmailBody,
									  FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate,
									  FORMAT(etc.EmailSentDate, 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate,
									  ETXN.CandidateID,
									  CandidateName = (isnull(cm.FirstName, '')+' '+ISNULL(cm.LastName, '')),
									  Um.DisplayUserName+' X '+isnull(um.Extension, 00) AS SentBy,
									  RequirementID = @RequirementID,
									  UM.RoleID,
									  COUNT(1) OVER() AS TotalCount
								FROM EmailToCandidate etc WITH (nolock)
									LEFT OUTER JOIN EmailToCandidateTxn ETXN WITH (nolock) ON ETXN.EmailToCandidateID = etc.EmailToCandidateID
									LEFT OUTER JOIN EmailToCandidateReadFlag ERF WITH (nolock) ON ETXN.EmailToCandidateTxnID = ERF.EmailToCandidateTxnID
									LEFT OUTER JOIN CandidateMaster cm WITH (nolock) ON cm.CandidateID = ETXN.CandidateID
									INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = etc.UserID
								WHERE etc.RequirementID = @RequirementID
									 AND UM.RoleID <> 23
									 AND etc.CompanyID = @ComapnyID
									 AND ((@SearchString <> '""'
											 AND (contains((etc.EmailSubject, etc.EmailBody, etc.EmailTo),@SearchString))
											 OR (contains( (CM.FirstName, CM.LastName, CM.Email, CM.Mobile), @SearchString)))
											 OR 
											 (@SearchString = '""' and 1=1))
						END
							
						END
				END

















































		  END TRY
      BEGIN CATCH
        EXEC uspErrorHandling
      END CATCH;
    END

GO

