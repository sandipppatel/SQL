CREATE PROCEDURE [Usp_EmailInbox_v1]   
/*    
	Author  : SANDIP PATEL    
	Updated NO  : 19/08/2015    
	Description : Retrive the Emails     
	Parameters : usp_EmailInbox_v1 1,100,48,1,0,0    
	Email Folder ID     43 => Inbox    47 => Sent    44 => Archive    1  => Talent Matched    3  => Resume Zapper    45 => Spam  46 => Delete  48 => Miscellaneous  21 => Delivery Failure

 
*/ 
 
@PageNo int = 1,
@PageSize int = 20,
@EmailFolderID int = 43,
@CompanyID int = 1,
@FromEmailID int = 0,
@ClientID int = 0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON;
    
    DECLARE @FirstRec int
    SELECT @FirstRec = (@PageNo - 1) * @PageSize
      
	 
		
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
			
    IF (@EmailFolderID = 48)
		BEGIN
		 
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
		  count(1) over() as TotalCount,
		  IsReply  =ESR.EmailSendReceiveTxnID,
		  IsAttachementExist =  CASE WHEN (SELECT
					Count(1) FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
				WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END
			 
		FROM EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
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
		 WHERE (ERR.RequirementID is null)
				AND (ERM.EmailFolderID = 48 OR ERM.EmailFolderID NOT IN (43, 47, 1, 3, 45, 44, 46, 21, 25, 51) or ERM.EmailFolderID is null) -- Added 51 emailfolderid for 'LinkedIn Response'
			AND ERM.CompanyID = @CompanyID 
		ORDER BY ERM.EmailActualDate  
			 OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY
			 OPTION (RECOMPILE);
			 
			 
		 
		END
    		
	 
	 
    
    SET NOCOUNT OFF;
    
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
  
END

GO

