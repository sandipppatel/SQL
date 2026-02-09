
CREATE PROCEDURE [usp_EmailFilterSearch]
/*  
 Author  : Nehal and Haresh & Nikita  
 Updated ON : 19/08/2015  
 Description : Filter the Email  
 Parameter : Exec USP_EmailFilterSearch  1,200,0,0,NULL,1, 43, 1,0  
*/ (@PageNo int = 1
, @PageSize int = 20
, @SearchIn int = 0
, @SearchInFolder int = 0
, @SearchText nvarchar(2000) = '""'
, @ClientID int = 0
, @EmailFolderID int = 43
, @CompanyID int = 1
, @FromEmailID int = 0)
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON

    DECLARE @FirstRec int

    SELECT
      @FirstRec = ((@PageNo - 1) * @PageSize)


    IF @EmailFolderID = 0
    BEGIN
      SET @EmailFolderID = NULL
    END

    IF @ClientID = 0
    BEGIN
      SET @ClientID = NULL
    END
	if (@SearchText = '' or @SearchText is null)
	BEGIN
		SET @SearchText  = '""'
	END
	
    DECLARE @FinalResult TABLE (
      EmailReceiveFromSvcID int
    )

    IF ( @SearchText <> '""')
    BEGIN
     
      IF @SearchIn = 1
      BEGIN
        --PRINT 'With Attachment'
        INSERT INTO @FinalResult
          SELECT
            erm.EmailReceiveFromSvcID
          FROM EmailReceiveFromSvcMaster erm WITH (NOLOCK)
          INNER JOIN EmailReceiveFromSvcAttachment ERA WITH (NOLOCK)
            ON ERA.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID
          WHERE CONTAINS((AttachmentName), @SearchText)
      END
      ELSE
      BEGIN
        --PRINT 'Without Attachment'
        INSERT INTO @FinalResult
          SELECT  erm.EmailReceiveFromSvcID
          FROM EmailReceiveFromSvcMaster erm WITH (NOLOCK)
          WHERE CONTAINS((
          EmailFrom
          , EmailBody
          , EmailSubject
          ), @SearchText)

      END
      
      if (@EmailFolderID = 48)
      BEGIN
		  
		  SELECT  
			ERM.EmailReceiveFromSvcID,
			ERM.EmailFrom,
			EmailSubject,
			FORMAT(EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
			ERM.EmailFolderID,
			CM.CandidateName,
			NULL AS RequirementCode,
			ISNULL(AcknowledgeFlag, 0) AS AcknowledgeFlag,
			EST.EmailStatusID,
			CM.CandidateID,
			NULL as RequirementID,
			ERM.EmailActualDate,
			IsReply= est.EmailSendReceiveTxnID
			,COUNT(0) OVER () AS TotalCount
			,IsAttachementExist =  CASE WHEN (SELECT
								Count(1) FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
								WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END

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
		  FROM @FinalResult tbl
		  INNER JOIN EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
			ON ERM.EmailReceiveFromSvcID = tbl.EmailReceiveFromSvcID
		  LEFT OUTER JOIN EmailReceiveFromSvcCandidate ERC WITH (NOLOCK)
			ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		  LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERR WITH (NOLOCK)
			ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		  LEFT OUTER JOIN vw_CandidateBasicSearch CM WITH (NOLOCK)
			ON ERC.CandidateID = CM.CandidateID
		  LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK)
			ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		  LEFT OUTER JOIN EmailSendReceiveTxn EST WITH (NOLOCK)
			ON EST.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
	     
		  WHERE (ERR.RequirementID is null or ERR.RequirementID = '')
			AND (ERM.EmailFolderID = 48 OR (ERM.EmailFolderID NOT IN (43, 47, 1, 3, 45, 44, 46, 21, 25) or ERM.EmailFolderID is null))
			AND ERM.CompanyID = @CompanyID
		 
		ORDER BY ERM.EmailActualDate  DESC
			OFFSET @FirstRec ROWS
		 FETCH NEXT @PageSize ROWS ONLY
			OPTION (RECOMPILE); 
	      
      END
      ELSE
      BEGIN

      
      SELECT  
        ERM.EmailReceiveFromSvcID,
        ERM.EmailFrom,
        EmailSubject,
        FORMAT(EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
        ERM.EmailFolderID,
        CM.CandidateName,
        RM.RequirementCode,
        ISNULL(AcknowledgeFlag, 0) AS AcknowledgeFlag,
        EST.EmailStatusID,
        CM.CandidateID,
        RM.RequirementID,
        ERM.EmailActualDate,
		IsReply = EST.EmailSendReceiveTxnID 
        ,COUNT(0) OVER () AS TotalCount
		,IsAttachementExist =  CASE WHEN (SELECT
					Count(1) FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
					WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END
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
      FROM @FinalResult tbl
      INNER JOIN EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
        ON ERM.EmailReceiveFromSvcID = tbl.EmailReceiveFromSvcID
      LEFT OUTER JOIN EmailReceiveFromSvcCandidate ERC WITH (NOLOCK)
        ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
      LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERR WITH (NOLOCK)
        ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
      LEFT OUTER JOIN vw_CandidateBasicSearch CM WITH (NOLOCK)
        ON ERC.CandidateID = CM.CandidateID
      LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK)
        ON RM.RequirementID = ERR.RequirementID
      LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK)
        ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
      LEFT OUTER JOIN EmailSendReceiveTxn EST WITH (NOLOCK)
        ON EST.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
      WHERE ((@SearchInFolder <> 1)
      OR (@SearchInFolder = 1
      AND ((@EmailFolderID = 43
      AND ERM.EmailFolderID NOT IN (43,47, 44, 45, 1, 3,46,21,25))
      OR (@EmailFolderID <> 43
      AND ERM.EmailFolderID = @EmailFolderID)))
      )
      AND ERM.CompanyID = @CompanyID
      AND  (@FromEmailID is null or @FromEmailID = 0 or ERM.FromEmailID = @FromEmailID)
 
      ORDER BY ERM.EmailActualDate  DESC 
			OFFSET @FirstRec ROWS
      FETCH NEXT @PageSize ROWS ONLY
			OPTION (RECOMPILE); 

	  END
    END
    ELSE
    BEGIN
      PRINT 'string null'
	  IF (@EmailFolderID = 48)
      BEGIN
		 
			SELECT  
				ERM.EmailReceiveFromSvcID,
				ERM.EmailFrom,
				EmailSubject,
				FORMAT(EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
				ERM.EmailFolderID
			   ,CM.CandidateName
				,null AS RequirementCode,
				ISNULL(AcknowledgeFlag, 0) AS AcknowledgeFlag,
				EST.EmailStatusID,
				CM.CandidateID,
				NULl as RequirementID,
				ERM.EmailActualDate
				,IsReply = EST.EmailSendReceiveTxnID
				,COUNT(0) OVER () AS TotalCount
				,IsAttachementExist =  CASE WHEN (SELECT
								Count(1) FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
								WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END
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
			  FROM EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
			  LEFT OUTER JOIN EmailReceiveFromSvcCandidate ERC WITH (NOLOCK)
				ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			  LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERR WITH (NOLOCK)
				ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			  LEFT OUTER JOIN vw_CandidateBasicSearch CM WITH (NOLOCK)
				ON ERC.CandidateID = CM.CandidateID
			  LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK)
				ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			  LEFT OUTER JOIN EmailSendReceiveTxn EST WITH (NOLOCK)
				ON EST.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			  WHERE (ERR.RequirementID is null or ERR.RequirementID = '')
		        AND ERM.CompanyID = @CompanyID
				AND (ERM.EmailFolderID = 48 OR (ERM.EmailFolderID NOT IN (43, 47, 1, 3, 45, 44, 46, 21, 25) or ERM.EmailFolderID is null))			   
			 
			 ORDER BY  ERM.EmailActualDate  DESC    
				OFFSET @FirstRec ROWS
			 FETCH NEXT @PageSize ROWS ONLY
				OPTION (RECOMPILE); 
		  
      END
      ELSE
      BEGIN
      --print 'No 48.'
		 
		SELECT   
			ERM.EmailReceiveFromSvcID,
			ERM.EmailFrom,
			EmailSubject,
			FORMAT(EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
			ERM.EmailFolderID,
			CM.CandidateName,
			RM.RequirementCode,
			ISNULL(AcknowledgeFlag, 0) AS AcknowledgeFlag,
			EST.EmailStatusID,
			CM.CandidateID,
			RM.RequirementID,
			ERM.EmailActualDate,
			IsReply= EST.EmailSendReceiveTxnID,
			COUNT(0) OVER () AS TotalCount,
			IsAttachementExist =  CASE WHEN (SELECT
						Count(1) FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)
						WHERE ESAT.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END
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
		  FROM EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
		  LEFT OUTER JOIN EmailReceiveFromSvcCandidate ERC WITH (NOLOCK)
			ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		  LEFT OUTER JOIN EmailReceiveFromSvcRequirement ERR WITH (NOLOCK)
			ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		  LEFT OUTER JOIN vw_CandidateBasicSearch CM WITH (NOLOCK)
			ON ERC.CandidateID = CM.CandidateID
		  LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK)
			ON RM.RequirementID = ERR.RequirementID
		  LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK)
			ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		  LEFT OUTER JOIN EmailSendReceiveTxn EST WITH (NOLOCK)
			ON EST.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		  WHERE ((@SearchInFolder <> 1) OR (@SearchInFolder = 1 AND ((@EmailFolderID = 43 AND ERM.EmailFolderID NOT IN (43, 47, 1, 3, 45, 44, 46, 21, 25))
		  OR (@EmailFolderID <> 43  AND ERM.EmailFolderID = @EmailFolderID))) )
		  AND ERM.CompanyID = @CompanyID
		  AND (@FromEmailID is null or @FromEmailID = 0 or ERM.FromEmailID = @FromEmailID)
		 
		  ORDER BY ERM.EmailActualDate  DESC    
			OFFSET @FirstRec ROWS
		  FETCH NEXT @PageSize ROWS ONLY
			OPTION (RECOMPILE);

	  END	  
    END;

    SET NOCOUNT OFF
  END TRY

  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH
END

GO

