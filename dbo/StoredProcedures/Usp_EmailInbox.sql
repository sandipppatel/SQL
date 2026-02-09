CREATE PROCEDURE [Usp_EmailInbox]   
/*    
	Author  : SANDIP PATEL    
	Updated NO  : 19/08/2015    
	Description : Retrive the Emails     
	Parameters : usp_EmailInbox 1,100,43,1,0,0    
	Email Folder ID     43 => Inbox    47 => Sent    44 => Archive    1  => Talent Matched    3  => Resume Zapper    45 => Spam  46 => Delete  48 => Miscellaneous  21 => Delivery Failure

FromEmailID    1  => staffing@rangam.com    17 => staffing@sourcepros.com      

IF FromEmailID is 0 or Null then consider ClientID, Otherwise IF ClientID is 0 or Null then consider FromEmailID  
If FromEmailID is 0 or Null and ClientID is 0 or NULL, then Emails considered as miscellanious folder.  
Select * from EmailFolderMaster
*/ 
--Declare 
@PageNo int = 1,
@PageSize int = 20,
@EmailFolderID int = 43,
@CompanyID int = 1,
@FromEmailID int = 0,
@ClientID int = 0,
@IsArchiveData bit = 1
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON;
    
    DECLARE @FirstRec int
    SELECT @FirstRec = (@PageNo - 1) * @PageSize
      
		--CREATE TABLE #tmpemail (
		--  EmailReceiveFromSvcID int
		--)
		
		IF @ClientID IS NOT NULL and @ClientID <> 0 and @ClientID <> ''
			BEGIN
			  SET @FromEmailID = 0
			END	
			
		IF @EmailFolderID IS NULL OR @EmailFolderID = 0
			BEGIN
			  SET @EmailFolderID = 43
			END
			
		IF ( @FromEmailID IS NULL OR @FromEmailID = 0 )	and ( @ClientID IS NULL OR @ClientID = 0 )
			BEGIN
				IF @EmailFolderID IS NULL OR @EmailFolderID = 0
					BEGIN
						SET @EmailFolderID = 48
					END
			END

		------Added by Nehal---------------
		IF (@EmailFolderID = 4 OR @EmailFolderID = 3
				OR @EmailFolderID = 16
				--OR @EmailFolderID = 21 ------- Comment Due to, to make User Specific emails
				OR @EmailFolderID = 25
				OR @EmailFolderID = 44
				OR @EmailFolderID = 45				
				--OR @EmailFolderID = 46	------- Comment Due to, to make User Specific emails 
				OR @EmailFolderID = 51 -- 'LinkedIn Response' folder
			)
			BEGIN
				SET @FromEmailID = 1
			END
		-----------------------------------
IF @IsArchiveData = 0
    BEGIN			
    IF (@EmailFolderID = 48)
		BEGIN
		--print 'Email Selected as Miscellanious'
		;WITH EmailReceiveFromSvcIDTemp AS(
		  SELECT ERM.EmailReceiveFromSvcID, Count(1) OVer() TCnt
		    FROM EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
				  LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERR WITH (NOLOCK)
				    ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID  
			 WHERE (ERR.RequirementID is null) 
				    AND (ERM.EmailFolderID = 48 OR ERM.EmailFolderID NOT IN (43, 47, 1, 3, 45, 44, 46, 21, 25, 51, 52) or ERM.EmailFolderID is null)
				    AND ERM.CompanyID = 1 
			  ORDER BY ERM.EmailActualDate Desc, ERM.EmailReceiveFromSvcID 
					   OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY
		  )

		SELECT
		  ERM.EmailReceiveFromSvcID,
		  EmailFrom,
		  EmailSubject,
		  FORMAT(EmailActualDate,'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
		  EmailFolderID,
		  CM.CandidateName,
		  RM.RequirementCode ,
		  ISNULL(EackF.AcknowledgeFlag,0) AS AcknowledgeFlag,
		  CM.CandidateID,
		  RM.RequirementID,
		  ERM.EmailActualDate,
			CASE WHEN EackF.AcknowledgeFlag IS NULL THEN  
			COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NULL THEN 1 END ) 
			ELSE 
				(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NOT NULL THEN 1 END ))
			END  
			AS Unread,
						  
						  
			CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN  
			COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN 1 END ) 
			ELSE 
				(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NULL THEN 1 END ))
			END  
			AS Replay,
		  TCnt as TotalCount,
		  IsReply  =ESR.EmailSendReceiveTxnID,
		  IsAttachementExist =  CASE WHEN (SELECT
					Count(1) FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
				WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END
				
		FROM EmailReceiveFromSvcIDTemp T
		INNER JOIN EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
		  ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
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
		LEFT OUTER JOIN EmailSendReceiveTxn ESR WITH (NOLOCK) 
		  ON ESR.EmailReceiveFromSvcID=erm.EmailReceiveFromSvcID
		 
		ORDER BY ERM.EmailActualDate Desc, ERM.EmailReceiveFromSvcID 
			 
			 OPTION (RECOMPILE);
			 
			 
		 
		END
    ELSE
		BEGIN
		-------------------------------------------------------------------------------------------------------
		 -------------------------------------------------------------------------------------------------
		 IF (@FromEmailID IS NULL OR @FromEmailID = 0)
			BEGIN
			----------RM.ClientID = @ClientID
				IF (@EmailFolderID = 43)
					BEGIN
					----@EmailFolderID = 43 AND (a.EmailFolderID NOT IN ( 47, 44, 45, 1, 3, 21 ) or a.EmailFolderID is null)
					;WITH EmailReceiveFromSvcIDTemp AS(
					   SELECT ERM.EmailReceiveFromSvcID, Count(1) OVER() TCnt
						FROM EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
							 LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERR WITH (NOLOCK)
								ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
							 LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK)
								ON RM.RequirementID = ERR.RequirementID  
						 WHERE RM.ClientID = @ClientID  
								AND (ERM.EmailFolderID NOT IN (47, 44, 45, 46, 1, 3, 21, 51, 52) or ERM.EmailFolderID is null)
							AND ERM.CompanyID = @CompanyID 
						   ORDER BY ERM.EmailActualDate Desc, ERM.EmailReceiveFromSvcID 
								    OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY
					   )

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
						  	CASE WHEN EackF.AcknowledgeFlag IS NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NOT NULL THEN 1 END ))
								END  
								AS Unread,
						  
						  
							CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NULL THEN 1 END ))
								END  
								AS Replay,
						  TCnt as TotalCount,

						  IsReply =  ESR.EmailSendReceiveTxnID,

						  IsAttachementExist =  CASE WHEN (SELECT
									Count(1) FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
								WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END
								
						FROM EmailReceiveFromSvcIDTemp T
						INNER JOIN EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
						  ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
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
						LEFT OUTER JOIN EmailSendReceiveTxn ESR WITH (NOLOCK) 
							ON ESR.EmailReceiveFromSvcID=erm.EmailReceiveFromSvcID
						 
						ORDER BY ERM.EmailActualDate Desc, ERM.EmailReceiveFromSvcID  
							  
							 OPTION (RECOMPILE);
						 
						 
							  
					END
				ELSE IF (@EmailFolderID <> 43)
					BEGIN
						----@EmailFolderID <> 43 AND a.EmailFolderID = @EmailFolderID
					 ;WITH EmailReceiveFromSvcIDTemp AS(
					   SELECT ERM.EmailReceiveFromSvcID, Count(1) OVER() TCnt
						FROM EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
							 LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERR WITH (NOLOCK)
								ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
							 LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK)
								ON RM.RequirementID = ERR.RequirementID  
						  WHERE RM.ClientID = @ClientID
								AND ERM.EmailFolderID = @EmailFolderID
							AND ERM.CompanyID = @CompanyID  
						   ORDER BY ERM.EmailActualDate Desc, ERM.EmailReceiveFromSvcID 
								    OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY
					   )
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
						  	CASE WHEN EackF.AcknowledgeFlag IS NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NOT NULL THEN 1 END ))
								END  
								AS Unread,
						  
						  
							CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NULL THEN 1 END ))
								END  
								AS Replay,
						  TCnt as TotalCount,
						  
						  IsReply =esr.EmailSendReceiveTxnID,
						  
						  IsAttachementExist =  CASE WHEN (SELECT
									Count(1) FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
								WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END
								
						FROM EmailReceiveFromSvcIDTemp T
						INNER JOIN EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
						  ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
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
						LEFT OUTER JOIN EmailSendReceiveTxn ESR WITH (NOLOCK) 
							ON ESR.EmailReceiveFromSvcID=erm.EmailReceiveFromSvcID
						
						ORDER BY ERM.EmailActualDate Desc, ERM.EmailReceiveFromSvcID  
							  
							 OPTION (RECOMPILE); 
							 
						 
					END
			
			END
		ELSE IF (@FromEmailID IS NOT NULL AND @FromEmailID <> 0)
			BEGIN
					----a.FromEmailID = @FromEmailID
					IF (@EmailFolderID = 43)
					BEGIN
					----@EmailFolderID = 43 AND (a.EmailFolderID NOT IN ( 47, 44, 45, 1, 3, 21  ) or a.EmailFolderID is null)
					;WITH EmailReceiveFromSvcIDTemp AS(
					   SELECT ERM.EmailReceiveFromSvcID, Count(1) OVER() TCnt
						FROM EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
						 WHERE ERM.FromEmailID = @FromEmailID 
						  AND (ERM.EmailFolderID NOT IN (47, 44, 45, 46, 1, 3, 21, 51, 52) or ERM.EmailFolderID is null)
						  AND ERM.CompanyID = @CompanyID  
						   ORDER BY ERM.EmailActualDate Desc, ERM.EmailReceiveFromSvcID 
								    OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY
					   )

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
						  	CASE WHEN EackF.AcknowledgeFlag IS NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NOT NULL THEN 1 END ))
								END  
								AS Unread,
						  
						  
							CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NULL THEN 1 END ))
								END  
								AS Replay,
						  TCnt as TotalCount,
						  
						  IsReply = ESR.EmailSendReceiveTxnID,
						  
						  IsAttachementExist =  CASE WHEN (SELECT
									Count(1) FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
								WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END
								
						FROM EmailReceiveFromSvcIDTemp T
						INNER JOIN EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
						  ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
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
						LEFT OUTER JOIN EmailSendReceiveTxn ESR WITH (NOLOCK) 
							ON ESR.EmailReceiveFromSvcID=erm.EmailReceiveFromSvcID
						
						ORDER BY ERM.EmailActualDate Desc, ERM.EmailReceiveFromSvcID
							  
							 OPTION (RECOMPILE);
					END
				ELSE IF (@EmailFolderID <> 43)
					BEGIN
					----@EmailFolderID <> 43 AND a.EmailFolderID = @EmailFolderID
					;WITH EmailReceiveFromSvcIDTemp AS(
					   SELECT ERM.EmailReceiveFromSvcID, Count(1) OVER() TCnt
						FROM EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
						 WHERE  ERM.FromEmailID = @FromEmailID
								AND ERM.EmailFolderID = @EmailFolderID
							AND ERM.CompanyID = @CompanyID  
						   ORDER BY ERM.EmailActualDate Desc, ERM.EmailReceiveFromSvcID 
								    OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY
					   )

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
						  	CASE WHEN EackF.AcknowledgeFlag IS NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NOT NULL THEN 1 END ))
								END  
								AS Unread,
						  
						  
							CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NULL THEN 1 END ))
								END  
								AS Replay,
						  TCnt as TotalCount,

						  IsReply = ESR.EmailSendReceiveTxnID,
								
						  IsAttachementExist =  CASE WHEN (SELECT
									Count(1) FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
								WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END
								
						FROM EmailReceiveFromSvcIDTemp T
						INNER JOIN EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
						  ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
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
						LEFT OUTER JOIN EmailSendReceiveTxn ESR WITH (NOLOCK) 
							ON ESR.EmailReceiveFromSvcID=erm.EmailReceiveFromSvcID
						 
						ORDER BY ERM.EmailActualDate Desc, ERM.EmailReceiveFromSvcID  
							 OPTION (RECOMPILE); 
							 							  
					END	
			END	
			
		---------------------------------------------------------------------------------------------------------
		
		END  
    END
IF @IsArchiveData = 1
    BEGIN
    --Select 'Records are from archive db'
     IF (@EmailFolderID = 48)
		BEGIN
		--print 'Email Selected as Miscellanious'
		;WITH EmailReceiveFromSvcIDTemp AS(
		  SELECT  EmailReceiveFromSvcID, Count(1) OVer() TCnt from 
		  (
		   SELECT ERM.EmailReceiveFromSvcID, ERM.EmailActualDate
		    FROM dbo.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
				  LEFT OUTER JOIN dbo.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK)
				    ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID  
			 WHERE (ERR.RequirementID is null) 
				    AND (ERM.EmailFolderID = 48 OR ERM.EmailFolderID NOT IN (43, 47, 1, 3, 45, 44, 46, 21, 25, 51, 52) or ERM.EmailFolderID is null)
				    AND ERM.CompanyID = 1 
				    			     
		  UNION ALL
		  Select ERM.EmailReceiveFromSvcID , ERM.EmailActualDate
		    FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
				  LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK)
				    ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID  
			 WHERE (ERR.RequirementID is null) 
				    AND (ERM.EmailFolderID = 48 OR ERM.EmailFolderID NOT IN (43, 47, 1, 3, 45, 44, 46, 21, 25, 51, 52) or ERM.EmailFolderID is null)
				    AND ERM.CompanyID = 1 
		  
				    )X
			  ORDER BY  X.EmailActualDate Desc,  x.EmailReceiveFromSvcID 
					   OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY


		  )

		SELECT
		  ERM.EmailReceiveFromSvcID,
		  EmailFrom,
		  EmailSubject,
		  FORMAT(EmailActualDate,'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
		  EmailFolderID,
		  CM.CandidateName,
		  RM.RequirementCode ,
		  ISNULL(EackF.AcknowledgeFlag,0) AS AcknowledgeFlag,
		  CM.CandidateID,
		  RM.RequirementID,
		  ERM.EmailActualDate,
			CASE WHEN EackF.AcknowledgeFlag IS NULL THEN  
			COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NULL THEN 1 END ) 
			ELSE 
				(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NOT NULL THEN 1 END ))
			END  
			AS Unread,
						  
						  
			CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN  
			COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN 1 END ) 
			ELSE 
				(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NULL THEN 1 END ))
			END  
			AS Replay,
		  TCnt as TotalCount,
		  IsReply  =ESR.EmailSendReceiveTxnID,
		  IsAttachementExist =  CASE WHEN (SELECT
					Count(1) FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
				WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END
				
		FROM EmailReceiveFromSvcIDTemp T
		INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
		  ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcCandidate ERC WITH (NOLOCK)
		  ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		LEFT OUTER JOIN vw_CandidateBasicSearch CM WITH (NOLOCK)
		  ON ERC.CandidateID = CM.CandidateID
		LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK)
		  ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK)
		  ON RM.RequirementID = ERR.RequirementID
		LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK)
		  ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailSendReceiveTxn ESR WITH (NOLOCK) 
		  ON ESR.EmailReceiveFromSvcID=erm.EmailReceiveFromSvcID
		
	UNION ALL 

		 

		SELECT
		  ERM.EmailReceiveFromSvcID,
		  EmailFrom,
		  EmailSubject,
		  FORMAT(EmailActualDate,'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
		  EmailFolderID,
		  CM.CandidateName,
		  RM.RequirementCode ,
		  ISNULL(EackF.AcknowledgeFlag,0) AS AcknowledgeFlag,
		  CM.CandidateID,
		  RM.RequirementID,
		  ERM.EmailActualDate,
			CASE WHEN EackF.AcknowledgeFlag IS NULL THEN  
			COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NULL THEN 1 END ) 
			ELSE 
				(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NOT NULL THEN 1 END ))
			END  
			AS Unread,
						  
						  
			CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN  
			COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN 1 END ) 
			ELSE 
				(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NULL THEN 1 END ))
			END  
			AS Replay,
		  TCnt as TotalCount,
		  IsReply  =ESR.EmailSendReceiveTxnID,
		  IsAttachementExist =  CASE WHEN (SELECT
					Count(1) FROM dbo.EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
				WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END
				
		FROM EmailReceiveFromSvcIDTemp T
		INNER JOIN dbo.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
		  ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		LEFT OUTER JOIN dbo.EmailReceiveFromSvcCandidate ERC WITH (NOLOCK)
		  ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		LEFT OUTER JOIN vw_CandidateBasicSearch CM WITH (NOLOCK)
		  ON ERC.CandidateID = CM.CandidateID
		LEFT OUTER JOIN dbo.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK)
		  ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		LEFT OUTER JOIN dbo.RequirementMaster RM WITH (NOLOCK)
		  ON RM.RequirementID = ERR.RequirementID
		LEFT OUTER JOIN dbo.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK)
		  ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		LEFT OUTER JOIN dbo.EmailSendReceiveTxn ESR WITH (NOLOCK) 
		  ON ESR.EmailReceiveFromSvcID=erm.EmailReceiveFromSvcID

		ORDER BY ERM.EmailActualDate Desc, ERM.EmailReceiveFromSvcID 
		
		 
		 
		END
    ELSE
		BEGIN
		-------------------------------------------------------------------------------------------------------
		 -------------------------------------------------------------------------------------------------
		 IF (@FromEmailID IS NULL OR @FromEmailID = 0)
			BEGIN
			----------RM.ClientID = @ClientID
				IF (@EmailFolderID = 43)
					BEGIN
					----@EmailFolderID = 43 AND (a.EmailFolderID NOT IN ( 47, 44, 45, 1, 3, 21 ) or a.EmailFolderID is null)
					;WITH EmailReceiveFromSvcIDTemp AS(

					   SELECT  EmailReceiveFromSvcID, Count(1) OVer() TCnt from 
						  (
						   SELECT ERM.EmailReceiveFromSvcID, ERM.EmailActualDate
						FROM dbo.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
							 LEFT OUTER JOIN dbo.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK)
								ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
							 LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK)
								ON RM.RequirementID = ERR.RequirementID  
						 WHERE RM.ClientID = @ClientID  
								AND (ERM.EmailFolderID NOT IN (47, 44, 45, 46, 1, 3, 21, 51, 52) or ERM.EmailFolderID is null)
							AND ERM.CompanyID = @CompanyID 

						  UNION ALL

						  SELECT ERM.EmailReceiveFromSvcID, ERM.EmailActualDate
						FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
							 LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK)
								ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
							 LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK)
								ON RM.RequirementID = ERR.RequirementID  
						 WHERE RM.ClientID = @ClientID  
								AND (ERM.EmailFolderID NOT IN (47, 44, 45, 46, 1, 3, 21, 51, 52) or ERM.EmailFolderID is null)
							AND ERM.CompanyID = @CompanyID 
							)X

						   ORDER BY X.EmailActualDate Desc, X.EmailReceiveFromSvcID 
								    OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY


					   )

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
						  	CASE WHEN EackF.AcknowledgeFlag IS NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NOT NULL THEN 1 END ))
								END  
								AS Unread,
						  
						  
							CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NULL THEN 1 END ))
								END  
								AS Replay,
						  TCnt as TotalCount,

						  IsReply =  ESR.EmailSendReceiveTxnID,

						  IsAttachementExist =  CASE WHEN (SELECT
									Count(1) FROM dbo.EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
								WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END
								
						FROM EmailReceiveFromSvcIDTemp T
						INNER JOIN dbo.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
						  ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN dbo.EmailReceiveFromSvcCandidate ERC WITH (NOLOCK)
						  ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN vw_CandidateBasicSearch CM WITH (NOLOCK)
						  ON ERC.CandidateID = CM.CandidateID
						LEFT OUTER JOIN dbo.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK)
						  ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK)
						  ON RM.RequirementID = ERR.RequirementID
						LEFT OUTER JOIN dbo.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK)
						  ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN dbo.EmailSendReceiveTxn ESR WITH (NOLOCK) 
							ON ESR.EmailReceiveFromSvcID=erm.EmailReceiveFromSvcID
					UNION ALL
					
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
						  	CASE WHEN EackF.AcknowledgeFlag IS NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NOT NULL THEN 1 END ))
								END  
								AS Unread,
						  
						  
							CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NULL THEN 1 END ))
								END  
								AS Replay,
						  TCnt as TotalCount,

						  IsReply =  ESR.EmailSendReceiveTxnID,

						  IsAttachementExist =  CASE WHEN (SELECT
									Count(1) FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
								WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END
								
						FROM EmailReceiveFromSvcIDTemp T
						INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
						  ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcCandidate ERC WITH (NOLOCK)
						  ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN vw_CandidateBasicSearch CM WITH (NOLOCK)
						  ON ERC.CandidateID = CM.CandidateID
						LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK)
						  ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK)
						  ON RM.RequirementID = ERR.RequirementID
						LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK)
						  ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailSendReceiveTxn ESR WITH (NOLOCK) 
							ON ESR.EmailReceiveFromSvcID=erm.EmailReceiveFromSvcID
								 
						ORDER BY ERM.EmailActualDate Desc, ERM.EmailReceiveFromSvcID  
							  
							 OPTION (RECOMPILE);
						 
						 
							  
					END
				ELSE IF (@EmailFolderID <> 43)
					BEGIN
						----@EmailFolderID <> 43 AND a.EmailFolderID = @EmailFolderID
					 ;WITH EmailReceiveFromSvcIDTemp AS(

					   Select EmailReceiveFromSvcID, Count(1) OVER() TCnt
					   FROM (
					   SELECT ERM.EmailReceiveFromSvcID, ERM.EmailActualDate
						FROM dbo.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
							 LEFT OUTER JOIN dbo.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK)
								ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
							 LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK)
								ON RM.RequirementID = ERR.RequirementID  
						  WHERE RM.ClientID = @ClientID
								AND ERM.EmailFolderID = @EmailFolderID
							AND ERM.CompanyID = @CompanyID
							  
					   UNION ALL

					   SELECT ERM.EmailReceiveFromSvcID, ERM.EmailActualDate
						FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
							 LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK)
								ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
							 LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK)
								ON RM.RequirementID = ERR.RequirementID  
						  WHERE RM.ClientID = @ClientID
								AND ERM.EmailFolderID = @EmailFolderID
							AND ERM.CompanyID = @CompanyID

							)X
						   ORDER BY X.EmailActualDate Desc, X.EmailReceiveFromSvcID 
								    OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY
					   )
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
						  	CASE WHEN EackF.AcknowledgeFlag IS NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NOT NULL THEN 1 END ))
								END  
								AS Unread,
						  
						  
							CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NULL THEN 1 END ))
								END  
								AS Replay,
						  TCnt as TotalCount,
						  
						  IsReply =esr.EmailSendReceiveTxnID,
						  
						  IsAttachementExist =  CASE WHEN (SELECT
									Count(1) FROM dbo.EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
								WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END
								
						FROM EmailReceiveFromSvcIDTemp T
						INNER JOIN dbo.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
						  ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN dbo.EmailReceiveFromSvcCandidate ERC WITH (NOLOCK)
						  ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN vw_CandidateBasicSearch CM WITH (NOLOCK)
						  ON ERC.CandidateID = CM.CandidateID
						LEFT OUTER JOIN dbo.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK)
						  ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN dbo.RequirementMaster RM WITH (NOLOCK)
						  ON RM.RequirementID = ERR.RequirementID
						LEFT OUTER JOIN dbo.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK)
						  ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN dbo.EmailSendReceiveTxn ESR WITH (NOLOCK) 
							ON ESR.EmailReceiveFromSvcID=erm.EmailReceiveFromSvcID
						
						UNION ALL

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
						  	CASE WHEN EackF.AcknowledgeFlag IS NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NOT NULL THEN 1 END ))
								END  
								AS Unread,
						  
						  
							CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NULL THEN 1 END ))
								END  
								AS Replay,
						  TCnt as TotalCount,
						  
						  IsReply =esr.EmailSendReceiveTxnID,
						  
						  IsAttachementExist =  CASE WHEN (SELECT
									Count(1) FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
								WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END
								
						FROM EmailReceiveFromSvcIDTemp T
						INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
						  ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcCandidate ERC WITH (NOLOCK)
						  ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN vw_CandidateBasicSearch CM WITH (NOLOCK)
						  ON ERC.CandidateID = CM.CandidateID
						LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK)
						  ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK)
						  ON RM.RequirementID = ERR.RequirementID
						LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK)
						  ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailSendReceiveTxn ESR WITH (NOLOCK) 
							ON ESR.EmailReceiveFromSvcID=erm.EmailReceiveFromSvcID
						

						ORDER BY ERM.EmailActualDate Desc, ERM.EmailReceiveFromSvcID  
							  
							 OPTION (RECOMPILE); 
							 
						 
					END
			
			END
		ELSE IF (@FromEmailID IS NOT NULL AND @FromEmailID <> 0)
			BEGIN
					----a.FromEmailID = @FromEmailID
					IF (@EmailFolderID = 43)
					BEGIN
					----@EmailFolderID = 43 AND (a.EmailFolderID NOT IN ( 47, 44, 45, 1, 3, 21  ) or a.EmailFolderID is null)
					;WITH EmailReceiveFromSvcIDTemp AS(

					   Select EmailReceiveFromSvcID, Count(1) OVER() TCnt FROM 
					   (
						  SELECT ERM.EmailReceiveFromSvcID, ERM.EmailActualDate
						    FROM dbo.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
							WHERE ERM.FromEmailID = @FromEmailID 
							 AND (ERM.EmailFolderID NOT IN (47, 44, 45, 46, 1, 3, 21, 51, 52) or ERM.EmailFolderID is null)
							 AND ERM.CompanyID = @CompanyID  

					   UNION ALL

					     SELECT ERM.EmailReceiveFromSvcID,  ERM.EmailActualDate
						  FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
						    WHERE ERM.FromEmailID = @FromEmailID 
							 AND (ERM.EmailFolderID NOT IN (47, 44, 45, 46, 1, 3, 21, 51, 52) or ERM.EmailFolderID is null)
							 AND ERM.CompanyID = @CompanyID
						  )X
						ORDER BY X.EmailActualDate Desc, X.EmailReceiveFromSvcID 
								    OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY
					   )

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
						  	CASE WHEN EackF.AcknowledgeFlag IS NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NOT NULL THEN 1 END ))
								END  
								AS Unread,
						  
						  
							CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NULL THEN 1 END ))
								END  
								AS Replay,
						  TCnt as TotalCount,
						  
						  IsReply = ESR.EmailSendReceiveTxnID,
						  
						  IsAttachementExist =  CASE WHEN (SELECT
									Count(1) FROM dbo.EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
								WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END
								
						FROM EmailReceiveFromSvcIDTemp T
						INNER JOIN dbo.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
						  ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN dbo.EmailReceiveFromSvcCandidate ERC WITH (NOLOCK)
						  ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN vw_CandidateBasicSearch CM WITH (NOLOCK)
						  ON ERC.CandidateID = CM.CandidateID
						LEFT OUTER JOIN dbo.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK)
						  ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN dbo.RequirementMaster RM WITH (NOLOCK)
						  ON RM.RequirementID = ERR.RequirementID
						LEFT OUTER JOIN dbo.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK)
						  ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN dbo.EmailSendReceiveTxn ESR WITH (NOLOCK) 
							ON ESR.EmailReceiveFromSvcID=erm.EmailReceiveFromSvcID
						
						UNION ALL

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
						  	CASE WHEN EackF.AcknowledgeFlag IS NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NOT NULL THEN 1 END ))
								END  
								AS Unread,
						  
						  
							CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NULL THEN 1 END ))
								END  
								AS Replay,
						  TCnt as TotalCount,
						  
						  IsReply = ESR.EmailSendReceiveTxnID,
						  
						  IsAttachementExist =  CASE WHEN (SELECT
									Count(1) FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
								WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END
								
						FROM EmailReceiveFromSvcIDTemp T
						INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
						  ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcCandidate ERC WITH (NOLOCK)
						  ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN vw_CandidateBasicSearch CM WITH (NOLOCK)
						  ON ERC.CandidateID = CM.CandidateID
						LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK)
						  ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK)
						  ON RM.RequirementID = ERR.RequirementID
						LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK)
						  ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailSendReceiveTxn ESR WITH (NOLOCK) 
							ON ESR.EmailReceiveFromSvcID=erm.EmailReceiveFromSvcID

						ORDER BY ERM.EmailActualDate Desc, ERM.EmailReceiveFromSvcID
							  
							 OPTION (RECOMPILE);
					END
				ELSE IF (@EmailFolderID <> 43)
					BEGIN
					----@EmailFolderID <> 43 AND a.EmailFolderID = @EmailFolderID
					;WITH EmailReceiveFromSvcIDTemp AS(

					   SELECT  EmailReceiveFromSvcID, Count(1) OVER() TCnt FROM
					   (
					   SELECT ERM.EmailReceiveFromSvcID, ERM.EmailActualDate
						FROM dbo.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
						 WHERE  ERM.FromEmailID = @FromEmailID
								AND ERM.EmailFolderID = @EmailFolderID
							AND ERM.CompanyID = @CompanyID  
					   
					   UNION ALL

					   SELECT ERM.EmailReceiveFromSvcID, ERM.EmailActualDate
						FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
						 WHERE  ERM.FromEmailID = @FromEmailID
								AND ERM.EmailFolderID = @EmailFolderID
							AND ERM.CompanyID = @CompanyID  
					   )X
						ORDER BY X.EmailActualDate Desc, X.EmailReceiveFromSvcID 
								    OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY
					   )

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
						  	CASE WHEN EackF.AcknowledgeFlag IS NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NOT NULL THEN 1 END ))
								END  
								AS Unread,
						  
						  
							CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NULL THEN 1 END ))
								END  
								AS Replay,
						  TCnt as TotalCount,

						  IsReply = ESR.EmailSendReceiveTxnID,
								
						  IsAttachementExist =  CASE WHEN (SELECT
									Count(1) FROM dbo.EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
								WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END
								
						FROM EmailReceiveFromSvcIDTemp T
						INNER JOIN dbo.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
						  ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN dbo.EmailReceiveFromSvcCandidate ERC WITH (NOLOCK)
						  ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN vw_CandidateBasicSearch CM WITH (NOLOCK)
						  ON ERC.CandidateID = CM.CandidateID
						LEFT OUTER JOIN dbo.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK)
						  ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN dbo.RequirementMaster RM WITH (NOLOCK)
						  ON RM.RequirementID = ERR.RequirementID
						LEFT OUTER JOIN dbo.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK)
						  ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN dbo.EmailSendReceiveTxn ESR WITH (NOLOCK) 
							ON ESR.EmailReceiveFromSvcID=erm.EmailReceiveFromSvcID
						 
					   UNION ALL 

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
						  	CASE WHEN EackF.AcknowledgeFlag IS NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN EackF.AcknowledgeFlag IS NOT NULL THEN 1 END ))
								END  
								AS Unread,
						  
						  
							CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN  
								COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NOT NULL THEN 1 END ) 
								ELSE 
									(COUNT(1) OVER()) - (COUNT(1) OVER(PARTITION BY CASE WHEN ESR.EmailReceiveFromSvcID IS NULL THEN 1 END ))
								END  
								AS Replay,
						  TCnt as TotalCount,

						  IsReply = ESR.EmailSendReceiveTxnID,
								
						  IsAttachementExist =  CASE WHEN (SELECT
									Count(1) FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
								WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END
								
						FROM EmailReceiveFromSvcIDTemp T
						INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
						  ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcCandidate ERC WITH (NOLOCK)
						  ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN vw_CandidateBasicSearch CM WITH (NOLOCK)
						  ON ERC.CandidateID = CM.CandidateID
						LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement ERR WITH (NOLOCK)
						  ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK)
						  ON RM.RequirementID = ERR.RequirementID
						LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK)
						  ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
						LEFT OUTER JOIN ArchiveDBData.Sourcepros.EmailSendReceiveTxn ESR WITH (NOLOCK) 
							ON ESR.EmailReceiveFromSvcID=erm.EmailReceiveFromSvcID
						 
						ORDER BY ERM.EmailActualDate Desc, ERM.EmailReceiveFromSvcID  
							 OPTION (RECOMPILE); 
							 							  
					END	
			END	
			
		---------------------------------------------------------------------------------------------------------
		
		END  
    END    	 
    
    SET NOCOUNT OFF;
    
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
  
END

GO

