CREATE PROCEDURE [Usp_EmailBasicSearch]
/*  
 Author		:  Nehalbhai and Hareshbhai  
 Created date	:  19/08/2015  
 Description	:  Basic Searching an Emails    
 Parameters	:  Exec Usp_EmailBasicSearch 1,2000,'""',43 ,1,0,159
				Exec Usp_EmailBasicSearch 1,20,'"RCI-AZ-01975"',43 ,1,0,159
				Exec Usp_EmailBasicSearch 1,20,'""',43 ,1,11,0
				Exec Usp_EmailBasicSearch 1,20,'"submit"',43 ,1,11,0
				
				Exec Usp_EmailBasicSearch 1,20,'""',43 ,1,0,0
				Exec Usp_EmailBasicSearch 1,20,'"Happy Holidays"',43 ,1,0,0
				Exec Usp_EmailBasicSearch 1,20,'System',43 ,1,11,0
				Exec Usp_EmailBasicSearch 1,20,'SQL or DBA or unix', 43 ,1,0,0
				Exec Usp_EmailBasicSearch 1,20, 'RCI-AZ-0225', 43,1,0,0
				Exec Usp_EmailBasicSearch 1,20, 'RCI-AZ-0225', 43,1,0,159
				Exec Usp_EmailBasicSearch 1,20, 'Crystal Phillips', 51,1,0,0
 
*/
 -- Declare	
    @PageNo INT = 1
	,@PageSize INT = 20
	,@SearchString VARCHAR(2000) = '""'
	,@EmailFolderID INT = 43
	,@CompanyID INT=1
	,@FromEmailID INT = 0
	,@ClientID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		SET ARITHABORT ON;

		DECLARE @FirstRec int
		SELECT @FirstRec = (@PageNo - 1) * @PageSize
      
		IF OBJECT_ID('tempdb..#tmpemail') IS NOT NULL
		  BEGIN  
			 DROP TABLE #tmpemail;
		  END
		     
		CREATE TABLE #tmpemail (
			  EmailReceiveFromSvcID int,
			  Unread int,
			  Replay int,
			  IsReply int,
			  TotalCount int
			)
			
			
		IF @ClientID IS NOT NULL and @ClientID <> 0 and @ClientID <> ''
			BEGIN
			  SET @FromEmailID = 0
			END
		ELSE
			 BEGIN
				SET 	 @ClientID = 0
		  	 END				
		
		IF @EmailFolderID IS NULL OR @EmailFolderID = 0
			BEGIN
			  SET @EmailFolderID = 43
			END
			
		IF ( @FromEmailID IS NULL OR @FromEmailID = 0  )	and ( @ClientID IS NULL OR @ClientID = 0 ) AND (@EmailFolderID <> 51)
			BEGIN
				SET @EmailFolderID = 48
			END
			
		IF (@SearchString is null or @SearchString = '')
			BEGIN 
				set @SearchString = '""'
			END	
		
		--select @EmailFolderID
		SELECT  @SearchString = dbo.udf_ProperStringforFullTextSearch(@SearchString)	
			
		IF (@EmailFolderID = 48)
			BEGIN
			--print 'Email Selected as Miscellanious'
	      
			INSERT INTO #tmpemail				
			SELECT
				ERM.EmailReceiveFromSvcID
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
				,EST.EmailSendReceiveTxnID
				,COUNT(1) Over() AS TotalCount 
			  FROM EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
			 -- LEFT OUTER JOIN 
			 -- (
				--SELECT 1 AS num,
				--COUNT(1) Replay
				--  FROM EmailReceiveFromSvcMaster a WITH (NOLOCK)
				--  INNER JOIN EmailSendReceiveTxn b WITH (NOLOCK) ON a.EmailReceiveFromSvcID = b.EmailReceiveFromSvcID
				--  LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERFSR WITH (NOLOCK) ON a.EmailReceiveFromSvcID = ERFSR.EmailReceiveFromSvcID 	
				--  WHERE EmailStatusID = 1 AND (ERFSR.Requirementid is null or  ERFSR.Requirementid = '')
				--  AND (
				--  			(@SearchString = '""' and 1=1 ) 
				--  					OR 
				--  			( @SearchString <> '""' and  CONTAINS (
				--  							(
				--  								a.EmailBody
				--  								,a.emailsubject
				--  								,a.emailto
				--  								,a.emailFrom
				--  							),@SearchString )
				--  			)
				--  		)
				--) EMailRP  ON EMailRP.num = 1
				--LEFT OUTER JOIN 
				--(
				-- SELECT 1 as num, COUNT(1) Unread FROM EmailReceiveFromSvcMaster  a WITH (NOLOCK)  
				--		LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERFSR WITH (NOLOCK)
				--						ON ERFSR.EmailReceiveFromSvcID = a.EmailReceiveFromSvcID
				--			Where 	(ERFSR.Requirementid is null or  ERFSR.Requirementid = '')
				--			AND NOT EXISTS (SELECT 1
				--					  FROM  EmailReceiveFromSvcACKFlag bb WITH (NOLOCK)
				--					  LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERFSR WITH (NOLOCK)
				--								ON ERFSR.EmailReceiveFromSvcID = bb.EmailReceiveFromSvcID
				--					  WHERE AcknowledgeFlag = 1 and  (ERFSR.Requirementid IS NULL OR  ERFSR.Requirementid = '')
				--					  AND bb.EmailReceiveFromSvcID = a.EmailReceiveFromSvcID)
				--			 AND ERM.CompanyID = 1
				--			 AND (  
				--					(a.EmailFolderID = 48 OR a.EmailFolderID NOT IN (43, 47, 1, 3, 45, 44, 46, 21) or a.EmailFolderID is null)
				--				 )		
				--			 AND (
				--  					(@SearchString = '""' and 1=1 ) 
				--  							OR 
				--  					( @SearchString <> '""' and  CONTAINS (
				--  									(
				--  										a.EmailBody
				--  										,a.emailsubject
				--  										,a.emailto
				--  										,a.emailFrom
				--  									),@SearchString )
				--  					)
				--  				 )
										 
				--) EMailUR ON EMailUR.num = 1

				LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERFSR1 WITH (NOLOCK) 
						ON ERFSR1.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
				LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK)
						ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
				LEFT OUTER JOIN EmailSendReceiveTxn EST WITH (NOLOCK)
						ON EST.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
				WHERE (ERFSR1.RequirementID is null or ERFSR1.RequirementID = '')
				AND (ERM.EmailFolderID = 48 OR ERM.EmailFolderID NOT IN (43, 47, 1, 3, 45, 44, 46, 21, 25, 51) or ERM.EmailFolderID is null)
				AND (
	  					(@SearchString = '""' and 1=1 ) 
	  							OR 
	  					( @SearchString <> '""' and  CONTAINS (
	  									(
	  										ERM.EmailBody
	  										,ERM.emailsubject
	  										,ERM.emailto
	  										,ERM.emailFrom
	  									),@SearchString )
	  					)
	  				 )
 
			END
		ELSE IF (@EmailFolderID = 51)
			BEGIN
			--print 'Email Selected from LinkedIn Response folder'
				INSERT INTO #tmpemail
				SELECT  
					ERM.EmailReceiveFromSvcID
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
					,EST.EmailSendReceiveTxnID
					,COUNT(1) Over() AS TotalCount 
				  FROM EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
			  LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERFSR1 WITH (NOLOCK)
					ON ERFSR1.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			  LEFT OUTER JOIN RequirementMaster RM1 WITH (NOLOCK)
					ON RM1.RequirementID = ERFSR1.RequirementID
			  LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK)
					ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			  LEFT OUTER JOIN EmailSendReceiveTxn EST WITH (NOLOCK)
					ON EST.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			  WHERE  ERM.EmailFolderID = @EmailFolderID
			  AND ERM.CompanyID = @CompanyID
			  AND  (
							(@SearchString = '""' and 1=1 ) 
									OR 
							( @SearchString <> '""' and  CONTAINS (
											(
												ERM.EmailBody
												,ERM.emailsubject
												,ERM.emailto
												,ERM.emailFrom
											),@SearchString )
							)
						)
			   ;
			END
		ELSE

			BEGIN
			--print 'Email Selected Other then Miscellanious folder'
				INSERT INTO #tmpemail
				SELECT  
					ERM.EmailReceiveFromSvcID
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
					,EST.EmailSendReceiveTxnID
					,COUNT(1) Over() AS TotalCount 
				  FROM EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
				--  LEFT OUTER JOIN 
				--  (
				--	SELECT
				--		1 AS num,
				--		COUNT(1) Replay
				--	  FROM EmailReceiveFromSvcMaster a WITH (NOLOCK)
				--	  INNER JOIN EmailSendReceiveTxn b WITH (NOLOCK)
				--		ON a.EmailReceiveFromSvcID = b.EmailReceiveFromSvcID
				--	  INNER  JOIN EmailReceiveFromSvcRequirement ERFSR WITH (NOLOCK)
				--		ON ERFSR.EmailReceiveFromSvcID = a.EmailReceiveFromSvcID
				--	  INNER JOIN RequirementMaster RM WITH (NOLOCK)
				--		ON Rm.RequirementID = ERFSR.RequirementID
				--	  WHERE EmailStatusID = 1
				--		  AND (
				--				(
				--					(
				--						@FromEmailID IS NULL
				--							OR @FromEmailID = 0
				--					)
				--					AND RM.ClientID = @ClientID
				--				)
				--				OR 
				--				(
				--					a.FromEmailID = @FromEmailID
				--				)
				--		  )
				--		  AND (
				--				(
				--					@EmailFolderID = 43
				--						AND (a.EmailFolderID NOT IN ( 47, 44, 45, 1, 3, 21  ) or a.EmailFolderID is null)
				--				)
				--				OR (
				--						@EmailFolderID <> 43
				--						AND a.EmailFolderID = @EmailFolderID
				--				)
				--		  )
				--		AND ERM.CompanyID = @CompanyID
				--		AND  (
				--				(@SearchString = '""' and 1=1 ) 
				--						OR 
				--				( @SearchString <> '""' and  CONTAINS (
				--								(
				--									a.EmailBody
				--									,a.emailsubject
				--									,a.emailto
				--									,a.emailFrom
				--								),@SearchString )
				--				)
				--			)
				--	) EMailRP ON EMailRP.num = 1
				--LEFT OUTER JOIN 
				--(
				
				--	SELECT 1 AS NUM, COUNT(1) Unread 
				--		FROM EmailReceiveFromSvcMaster a WITH(NOLOCK)
				--		  LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERFSR11 WITH (NOLOCK)
				--			ON ERFSR11.EmailReceiveFromSvcID = a.EmailReceiveFromSvcID
				--		  LEFT OUTER JOIN RequirementMaster RM11 WITH (NOLOCK)
				--			ON RM11.RequirementID = ERFSR11.RequirementID
				--	Where Not Exists (Select 1 from EmailReceiveFromSvcACKFlag ERAF 
				--		Where ERAF.EmailReceiveFromSvcID = a.EmailReceiveFromSvcID and AcknowledgeFlag = 1)  
				--		AND  (
				--				(
				--				  (
				--					  @FromEmailID IS NULL
				--					OR @FromEmailID = 0
				--				  ) 
				--				  AND RM11.ClientID = @ClientID
				--			  )
				--		OR (
				--				a.FromEmailID = @FromEmailID  
				--			)
				--		  )
				--	  AND (
				--			  (
				--				  @EmailFolderID = 43
				--				  AND (a.EmailFolderID NOT IN (47, 44, 45, 1, 3, 21) or a.EmailFolderID is null)
				--			  )
				--	  OR (
				--			  @EmailFolderID <> 43
				--			  AND a.EmailFolderID = @EmailFolderID
				--		  )
				--		)
				--	  AND  (
				--			(@SearchString = '""' and 1=1 ) 
				--					OR 
				--			( @SearchString <> '""' and  CONTAINS (
				--							(
				--								a.EmailBody
				--								,a.emailsubject
				--								,a.emailto
				--								,a.emailFrom
				--							),@SearchString )
				--			)
				--		)		
				--	) EMailUR ON EMailUR.num = 1
			  LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERFSR1 WITH (NOLOCK)
					ON ERFSR1.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			  LEFT OUTER JOIN RequirementMaster RM1 WITH (NOLOCK)
					ON RM1.RequirementID = ERFSR1.RequirementID
			  LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK)
					ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			  LEFT OUTER JOIN EmailSendReceiveTxn EST WITH (NOLOCK)
					ON EST.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			  WHERE(
				  (
					  (
						  @FromEmailID IS NULL
						  OR @FromEmailID = 0
					  )
					AND 
					 ( ((@ClientID = 0 ) and 1=1)
					   OR (@ClientID <> 0 and
					RM1.ClientID = @ClientID))
				  )
				  OR (
					   (
						  @FromEmailID IS NOT NULL
						  AND @FromEmailID <> 0
					  )
					AND	ERM.FromEmailID = @FromEmailID
				  )
				)
			  AND	
				(
				  (
					  @EmailFolderID = 43
					  AND (ERM.EmailFolderID NOT IN (
							47, 44, 45, 46, 1, 3, 21
					  ) or ERM.EmailFolderID is null)
					)
				OR (
					  @EmailFolderID <> 43
					  AND ERM.EmailFolderID = @EmailFolderID
				  )
				)
			  AND ERM.CompanyID = @CompanyID
			  AND  (
							(@SearchString = '""' and 1=1 ) 
									OR 
							( @SearchString <> '""' and  CONTAINS (
											(
												ERM.EmailBody
												,ERM.emailsubject
												,ERM.emailto
												,ERM.emailFrom
											),@SearchString )
							)
						)
			   ;
		      
			END  
		
		
		 --Select * from #tmpemail
	
		SELECT
		  ERM.EmailReceiveFromSvcID,
		  EmailFrom,
		  EmailSubject,
		  FORMAT(EmailActualDate,'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
		  EmailFolderID,
		  CM.CandidateName,
		  RM.RequirementCode,
		  ISNULL(EackF.AcknowledgeFlag,0) AS AcknowledgeFlag,
		  CM.CandidateID,
		  RM.RequirementID,
		  ERM.EmailActualDate,
		  tt.Unread,
		  tt.Replay,
		  tt.TotalCount,	
		  tt.IsReply,
		  IsAttachementExist =  CASE WHEN (SELECT
					Count(1) FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
				WHERE ESAT.EmailReceiveFromSvcID = tt.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END 
		 			
		FROM #tmpemail tt
		INNER JOIN EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
		  ON tt.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		LEFT OUTER JOIN EmailReceiveFromSvcCandidate ERC WITH (NOLOCK)
		  ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		LEFT OUTER JOIN vw_CandidateBasicSearch CM WITH (NOLOCK)
		  ON ERC.CandidateID = CM.CandidateID
		LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERR WITH (NOLOCK)
		  ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK)
		  ON RM.RequirementID = ERR.RequirementID
		LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK)
		  ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		ORDER BY ERM.EmailActualDate Desc 
			 OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY
			 OPTION (RECOMPILE);
	    
   
	DROP TABLE #tmpemail;
		
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH
END

GO

