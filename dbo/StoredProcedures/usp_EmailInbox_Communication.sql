


---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [dbo].[usp_EmailInbox_Communication]
/*
	Author		:	Haresh 
	Created date:	01-12-2015
	Description	:	Requirement OR Candidate Inbox
					Changed logic for isReply and added acknoleddge flag-nikita-14/7/16
					Removed Reply Flag:not used on frontend -nikita-14/7/16
 	Parameters	:	EXEC	 [dbo].[usp_EmailInbox_Communication] 
						@Flag =1, 
						@PageNo  = 1,  
						@PageSize  = 20,
						@ID  = 33225
*/
	(
	@Flag INT = NULL
	,@PageNo INT = 1
	,@PageSize INT = 20
	,@ID INT = NULL,
	@RdFrom   INT = 0)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		DECLARE @FirstRec INT

		SELECT @FirstRec = (@PageNo - 1) * @PageSize


		IF (@RdFrom = 0)
        BEGIN
			IF (@Flag = 1)
				BEGIN
			-- for requirement Inbox
			SELECT rvc.EmailReceiveFromSvcID
				,rvc.EmailFrom
				,FORMAT(rvc.EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate
				,rvc.EmailSubject
				,rvcCan.CandidateID
				,CM.CandidateName
				,IsReply = CASE 
					WHEN (select count(0) from EmailSendReceiveTxn EST WITH (NOLOCK) where 
						 EST.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
					and  EST.EmailStatusID = 1 )>0
						THEN 1
					ELSE 0
					END
				,ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag
				,RequirementID=@ID
				,COUNT(1) OVER () AS TotalCount
			FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)
			INNER JOIN EmailReceiveFromSvcRequirement rvcRe WITH (NOLOCK) ON rvcRe.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
			LEFT OUTER JOIN EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK) ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
			LEFT OUTER JOIN vw_CandidateBasicSearch cm WITH (NOLOCK) ON cm.CandidateID = rvcCan.CandidateID
			LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
			
			WHERE rvcRe.RequirementID = @ID
				AND EmailFrom <> 'MicrosoftExchange329e71ec88ae4615bbc36ab6ce41109e@rangam.com'
				AND rvc.EmailFolderID not in (52) --rvc.EmailTo NOT LIKE '%rangamcares@rangam.com%'
			ORDER BY rvc.EmailActualDate DESC OFFSET @FirstRec Rows

			FETCH NEXT @PageSize ROWS ONLY;
		END
			ELSE IF (@Flag = 2)
				BEGIN
			-- for Candidate Inbox
			SELECT rvc.EmailReceiveFromSvcID
				,rvc.EmailFrom
				,FORMAT(rvc.EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate
				,rvc.EmailSubject
				,RM.RequirementID
				,RM.RequirementCode
				,IsReply = CASE 
					WHEN (select count(0) from EmailSendReceiveTxn EST WITH (NOLOCK) where 
						 EST.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
					and  EST.EmailStatusID = 1 )>0
						THEN 1
					ELSE 0
					END
				,ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag
				,CandidateID=@ID
				,COUNT(1) OVER () AS TotalCount
			FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)
			INNER JOIN EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK) ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
			LEFT OUTER JOIN EmailReceiveFromSvcRequirement rvcRe WITH (NOLOCK) ON rvcRe.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
			LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON rm.RequirementID = rvcRe.RequirementID
			LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
			--LEFT OUTER JOIN EmailSendReceiveTxn EST WITH (NOLOCK) ON EST.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
			WHERE rvcCan.CandidateID = @ID
			AND rvc.EmailFolderID not in (52) -- rvc.EmailTo NOT LIKE '%rangamcares@rangam.com%'
			ORDER BY rvc.EmailActualDate DESC OFFSET @FirstRec Rows

			FETCH NEXT @PageSize ROWS ONLY;
		END
		END
		ELSE
			BEGIN
				SELECT rvc.EmailReceiveFromSvcID
				,rvc.EmailFrom
				,FORMAT(rvc.EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate
				,rvc.EmailSubject
				,RM.RequirementID
				,RM.RequirementCode
				,IsReply = CASE 
					WHEN (select count(0) from EmailSendReceiveTxn EST WITH (NOLOCK) where 
						 EST.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
					and  EST.EmailStatusID = 1 )>0
						THEN 1
					ELSE 0
					END
				,ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag
				,CandidateID=@ID
				,COUNT(1) OVER () AS TotalCount
			FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)
			INNER JOIN EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK) ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
			LEFT OUTER JOIN EmailReceiveFromSvcRequirement rvcRe WITH (NOLOCK) ON rvcRe.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
			LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON rm.RequirementID = rvcRe.RequirementID
			LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
			--LEFT OUTER JOIN EmailSendReceiveTxn EST WITH (NOLOCK) ON EST.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
			WHERE rvcCan.CandidateID = @ID
			AND rvc.EmailFolderID = 52 -- rvc.EmailTo LIKE '%rangamcares@rangam.com%'
			ORDER BY rvc.EmailActualDate DESC OFFSET @FirstRec Rows
			END



	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

