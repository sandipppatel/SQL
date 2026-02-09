CREATE PROCEDURE [usp_EmailAdvanceSearch]
	/*  
 Author:  Nehal and Haresh & Nikita  
 Updated date:  19/08/2015  
 Description: Advance Searching en Emails    
 Parameters:  exec   usp_EmailAdvanceSearch  1,20,'ruchi@vasginc.com','"developer*"',  
      '"hotlist"',NULL,NULL,'43','1',1  
   
 =============================================  
*/
	(
	@PageNo INT = 1
	,@PageSize INT = 20
	,@Sender NVARCHAR(255) = NULL
	,@MessageBody NVARCHAR(2000) = NULL
	,@Subject NVARCHAR(350) = NULL
	,@FromDate DATETIME = NULL
	,@ToDate DATETIME = NULL
	,@EmailFolderID INT = 43
	,@CompanyID INT = 1
	,@FromEmailID INT = 0
	)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		DECLARE @FirstRec INT

		SELECT @FirstRec = (@PageNo - 1) * @PageSize

		DECLARE @cmd VARCHAR(MAX)
		DECLARE @SearchString VARCHAR(1200) = NULL

		IF (@Sender IS NOT NULL AND @Sender <> '')
		BEGIN
			SET @SearchString = isnull(@SearchString, ' ') + @Sender + ' or '
		END

		IF (@MessageBody IS NOT NULL AND @MessageBody <> '')
		BEGIN
			SET @SearchString = isnull(@SearchString, ' ') + @MessageBody + ' or '
		END

		IF (@Subject IS NOT NULL AND @Subject <> '')
		BEGIN
			SET @SearchString = isnull(@SearchString, ' ') + @Subject + ' or '
		END

		IF (@SearchString = NULL OR @SearchString='')
		BEGIN
			SET @SearchString = '""'
		END

		PRINT @SearchString

		IF @ToDate IS NULL
		BEGIN
			SET @ToDate = GETDATE()
		END

		IF @FromDate IS NULL
		BEGIN
			SET @FromDate = DATEADD(year, - 20, getdate())
		END

		IF (
				@SearchString <> '""'
				AND @SearchString IS NOT NULL
				)
		BEGIN
			SET @SearchString = LEFT(@Searchstring, LEN(@Searchstring) - 3)

			IF (@EmailFolderID = 48)
			BEGIN
				 

					SELECT  
						 ERM.EmailReceiveFromSvcID
						,ERM.EmailFrom
						,ERM.EmailSubject
						,FORMAT(ERM.EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate
						,ERM.EmailFolderID
						,CM.CandidateName
						,NULL AS RequirementCode
						,isnull(AcknowledgeFlag, 0) AS AcknowledgeFlag
						,EST.EmailStatusID
						,CM.CandidateID
						,err.RequirementID
						,ERM.EmailActualDate
						,IsReply = EST.EmailSendReceiveTxnID  
						,COUNT(0) OVER () AS TotalCount
						,IsAttachementExist = CASE 
							WHEN (
									SELECT Count(1)
									FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
									WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
									) > 1
								THEN 1
							ELSE 0
							END
						,CASE WHEN EackF.AcknowledgeFlag IS NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NOT NULL THEN 1 END ))
								END  
								AS Unread,
						  
						  
							CASE WHEN EST.EmailReceiveFromSvcID IS NOT NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN EST.EmailReceiveFromSvcID IS NOT NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN EST.EmailReceiveFromSvcID IS NULL THEN 1 END ))
								END  
								AS Replay
					FROM EmailReceiveFromSvcMaster erm WITH (NOLOCK)
					LEFT OUTER JOIN EmailReceiveFromSvcCandidate erc WITH (NOLOCK) ON erc.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
					LEFT OUTER JOIN EmailReceiveFromSvcRequirement err WITH (NOLOCK) ON err.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
					LEFT OUTER JOIN vw_CandidateBasicSearch cm WITH (NOLOCK) ON erc.CandidateID = cm.CandidateID
					LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
					LEFT OUTER JOIN EmailSendReceiveTxn EST WITH (NOLOCK) ON EST.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
					WHERE CONTAINS (
							(
								erm.EmailFrom
								,erm.EmailBody
								,erm.EmailSubject
								)
							,@SearchString
							)
						AND (
							err.RequirementID IS NULL
							OR err.RequirementID = ''
							)
						AND ERM.CompanyID = @CompanyID
						AND isnull(erm.EmailActualDate, getdate()) BETWEEN @FromDate
							AND @ToDate
				 
				ORDER BY ERM.EmailActualDate DESC 
					OFFSET @FirstRec Rows
				FETCH NEXT @PageSize ROWS ONLY
					OPTION (RECOMPILE);
			END
			ELSE
			BEGIN
					 
					 
					SELECT ERM.EmailReceiveFromSvcID
						,ERM.EmailFrom
						,ERM.EmailSubject
						,FORMAT(ERM.EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate
						,ERM.EmailFolderID
						,CM.CandidateName
						,RM.RequirementCode
						,isnull(AcknowledgeFlag, 0) AS AcknowledgeFlag
						,EST.EmailStatusID
						,CM.CandidateID
						,RM.RequirementID
						,ERM.EmailActualDate
						,IsReply = EST.EmailSendReceiveTxnID
						,COUNT(0) OVER () AS TotalCount
						,IsAttachementExist = CASE 
							WHEN (
									SELECT Count(1)
									FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
									WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
									) > 1
								THEN 1
							ELSE 0
							END
						 ,CASE WHEN EackF.AcknowledgeFlag IS NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NOT NULL THEN 1 END ))
								END  
								AS Unread
						,CASE WHEN EST.EmailReceiveFromSvcID IS NOT NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN EST.EmailReceiveFromSvcID IS NOT NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN EST.EmailReceiveFromSvcID IS NULL THEN 1 END ))
								END  
								AS Replay
					FROM EmailReceiveFromSvcMaster erm WITH (NOLOCK)
					LEFT OUTER JOIN EmailReceiveFromSvcCandidate erc WITH (NOLOCK) ON erc.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
					LEFT OUTER JOIN EmailReceiveFromSvcRequirement err WITH (NOLOCK) ON err.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
					LEFT OUTER JOIN vw_CandidateBasicSearch CM WITH (NOLOCK) ON erc.CandidateID = cm.CandidateID
					LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = err.RequirementID
					LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
					LEFT OUTER JOIN EmailSendReceiveTxn EST WITH (NOLOCK) ON EST.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
					WHERE CONTAINS (
							(
								erm.EmailFrom
								,erm.EmailBody
								,erm.EmailSubject
								)
							,@SearchString
							)
						AND (
							(
								@EmailFolderID = 43
								AND ERM.EmailFolderID NOT IN (
									47
									,44
									,45
									,1
									,3
									)
								)
							OR (
								@EmailFolderID <> 43
								AND ERM.EmailFolderID = @EmailFolderID
								)
							)
						AND ERM.CompanyID = @CompanyID
						AND (
							@FromEmailID IS NULL
							OR @FromEmailID = 0
							OR ERM.FromEmailID = @FromEmailID
							)
						AND isnull(erm.EmailActualDate, getdate()) BETWEEN @FromDate
							AND @ToDate
				ORDER BY ERM.EmailActualDate DESC 
					OFFSET @FirstRec Rows
				FETCH NEXT @PageSize ROWS ONLY
					OPTION (RECOMPILE);
			END
		END
		ELSE
		BEGIN
			IF (@EmailFolderID = 48)
			BEGIN
					
					SELECT ERM.EmailReceiveFromSvcID
						,ERM.EmailFrom
						,ERM.EmailSubject
						,FORMAT(ERM.EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate
						,ERM.EmailFolderID
						,CM.CandidateName
						,NULL AS RequirementCode
						,isnull(AcknowledgeFlag, 0) AS AcknowledgeFlag
						,EST.EmailStatusID
						,CM.CandidateID
						,err.RequirementID
						,ERM.EmailActualDate
						,IsReply = est.EmailSendReceiveTxnID
						,COUNT(0) OVER () AS TotalCount
						,IsAttachementExist = CASE 
							WHEN (
									SELECT Count(1)
									FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
									WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
									) > 1
								THEN 1
							ELSE 0
							END
						,CASE WHEN EackF.AcknowledgeFlag IS NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NOT NULL THEN 1 END ))
								END  
								AS Unread
						,CASE WHEN EST.EmailReceiveFromSvcID IS NOT NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN EST.EmailReceiveFromSvcID IS NOT NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN EST.EmailReceiveFromSvcID IS NULL THEN 1 END ))
								END  
								AS Replay
					FROM EmailReceiveFromSvcMaster erm WITH (NOLOCK)
					LEFT OUTER JOIN EmailReceiveFromSvcCandidate erc WITH (NOLOCK) ON erc.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
					LEFT OUTER JOIN EmailReceiveFromSvcRequirement err WITH (NOLOCK) ON err.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
					LEFT OUTER JOIN vw_CandidateBasicSearch CM WITH (NOLOCK) ON erc.CandidateID = cm.CandidateID
					LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
					LEFT OUTER JOIN EmailSendReceiveTxn EST WITH (NOLOCK) ON EST.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
					WHERE (
							err.RequirementID IS NULL
							OR err.RequirementID = ''
							)
						AND ERM.CompanyID = @CompanyID
						AND isnull(erm.EmailActualDate, getdate()) BETWEEN @FromDate
							AND @ToDate
				
				ORDER BY ERM.EmailActualDate DESC 
					OFFSET @FirstRec Rows
				FETCH NEXT @PageSize ROWS ONLY
					OPTION (RECOMPILE);
			END
			ELSE
			BEGIN
					  
					SELECT  ERM.EmailReceiveFromSvcID
						,ERM.EmailFrom
						,EmailSubject
						,FORMAT(ERM.EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate
						,ERM.EmailFolderID
						,CM.CandidateName
						,RM.RequirementCode
						,isnull(AcknowledgeFlag, 0) AS AcknowledgeFlag
						,EST.EmailStatusID
						,CM.CandidateID
						,RM.RequirementID
						,ERM.EmailActualDate
						,IsReply = EST.EmailSendReceiveTxnID
						,COUNT(0) OVER () AS TotalCount
						,IsAttachementExist = CASE 
							WHEN (
									SELECT Count(1)
									FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
									WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
									) > 1
								THEN 1
							ELSE 0
							END
						,CASE WHEN EackF.AcknowledgeFlag IS NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NOT NULL THEN 1 END ))
								END  
								AS Unread
						,CASE WHEN EST.EmailReceiveFromSvcID IS NOT NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN EST.EmailReceiveFromSvcID IS NOT NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN EST.EmailReceiveFromSvcID IS NULL THEN 1 END ))
								END  
								AS Replay
					FROM EmailReceiveFromSvcMaster erm WITH (NOLOCK)
					LEFT OUTER JOIN EmailReceiveFromSvcCandidate erc WITH (NOLOCK) ON erc.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
					LEFT OUTER JOIN EmailReceiveFromSvcRequirement err WITH (NOLOCK) ON err.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
					LEFT OUTER JOIN vw_CandidateBasicSearch CM WITH (NOLOCK) ON erc.CandidateID = cm.CandidateID
					LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = err.RequirementID
					LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
					LEFT OUTER JOIN EmailSendReceiveTxn EST WITH (NOLOCK) ON EST.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
					WHERE (
							(
								@EmailFolderID = 43
								AND ERM.EmailFolderID NOT IN (
									47
									,44
									,45
									,1
									,3
									)
								)
							OR (
								@EmailFolderID <> 43
								AND ERM.EmailFolderID = @EmailFolderID
								)
							)
						AND erm.CompanyID = @CompanyID
						AND (
							@FromEmailID IS NULL
							OR @FromEmailID = 0
							OR ERM.FromEmailID = @FromEmailID
							)
						AND isnull(erm.EmailActualDate, getdate()) BETWEEN @FromDate
							AND @ToDate
					 
				ORDER BY ERM.EmailActualDate DESC 
					OFFSET @FirstRec Rows
				FETCH NEXT @PageSize ROWS ONLY
					OPTION (RECOMPILE);
			END
		END

		-- Turn NOCOUNT back OFF  
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH
END

GO

