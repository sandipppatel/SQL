
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [usp_EmailOutbox_Communication] 
/*
	Author		:	Haresh 
	Created date:	01-12-2015
	Description	:	Requirement OR Candidate Outbox
					Change Added etension in sentby -nikita
 	Parameters	:	EXEC	 [dbo].[usp_EmailOutbox_Communication] 
						@Flag =null, 
						@PageNo  = 1,  
						@PageSize  = 20,
						@ID  = NULL
*/
(
	@Flag int=null, 
	@PageNo INT = 1,  
	@PageSize INT = 20,
	@ID int= NULL,
	@RdFrom   INT = 0)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	DECLARE @FirstRec INT  
	SELECT @FirstRec = (@PageNo - 1) * @PageSize  

	IF (@RdFrom = 0)
        BEGIN
			If(@Flag=1)
				BEGIN
		-- for requirement outbox
		select etc.EmailToCandidateID
			,EmailTo=isnull(CM.Email,etc.EmailTo)
			,etc.EmailSubject
			,FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate
			,FORMAT(etc.EmailSentDate , 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate
			,ETXN.CandidateID
			,CM.CandidateName
			,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SentBy  
			,RequirementID=@ID 
			,COUNT(1) over() as TotalCount
			 from EmailToCandidate etc with(nolock)
			left outer join EmailToCandidateTxn ETXN with(nolock) on ETXN.EmailToCandidateID=etc.EmailToCandidateID
			left outer join EmailToCandidateReadFlag ERF with(nolock) on ETXN.EmailToCandidateTxnID=ERF.EmailToCandidateTxnID
			left outer join vw_CandidateBasicSearch cm with(nolock) on cm.CandidateID=ETXN.CandidateID
			INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = etc.UserID
			where etc.RequirementID=@ID
			AND UM.RoleID <> 23
			Order by etc.EmailSentDate desc  
			OFFSET @FirstRec Rows  
		FETCH NEXT @PageSize ROWS ONLY;  
    END
			ELSE IF(@Flag=2)
				BEGIN
			-- for Candidate outbox
			select etc.EmailToCandidateID
			,EmailTo=isnull(CM.Email,etc.EmailTo)
			,etc.EmailSubject
			,FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate
			,FORMAT(etc.EmailSentDate , 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate
			,RM.RequirementID
			,rm.RequirementCode
			,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SentBy
			,CandidateID=@ID 
			,COUNT(1) over() as TotalCount
			from EmailToCandidate etc with(nolock)
			INNER join EmailToCandidateTxn ETXN with(nolock) on ETXN.EmailToCandidateID=etc.EmailToCandidateID
			left outer join EmailToCandidateReadFlag ERF with(nolock) on ETXN.EmailToCandidateTxnID=ERF.EmailToCandidateTxnID
			left outer join CandidateMaster cm with(nolock) on cm.CandidateID=ETXN.CandidateID
			left outer join RequirementMaster rm with(nolock) on rm.RequirementID=etc.RequirementID
			INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = etc.UserID
			where ETXN.CandidateID=@ID
			AND UM.RoleID <> 23
			Order by etc.EmailSentDate desc  
			OFFSET @FirstRec Rows  
			FETCH NEXT @PageSize ROWS ONLY;  
		END
		END
	ELSE
		BEGIN
			select etc.EmailToCandidateID
			,EmailTo=isnull(CM.Email,etc.EmailTo)
			,etc.EmailSubject
			,FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate
			,FORMAT(etc.EmailSentDate , 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate
			,RM.RequirementID
			,rm.RequirementCode
			,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SentBy
			,CandidateID=@ID 
			,COUNT(1) over() as TotalCount
			from EmailToCandidate etc with(nolock)
			INNER join EmailToCandidateTxn ETXN with(nolock) on ETXN.EmailToCandidateID=etc.EmailToCandidateID
			left outer join EmailToCandidateReadFlag ERF with(nolock) on ETXN.EmailToCandidateTxnID=ERF.EmailToCandidateTxnID
			left outer join CandidateMaster cm with(nolock) on cm.CandidateID=ETXN.CandidateID
			left outer join RequirementMaster rm with(nolock) on rm.RequirementID=etc.RequirementID
			INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = etc.UserID
			where ETXN.CandidateID=@ID
			AND UM.RoleID = 23
			Order by etc.EmailSentDate desc  
			OFFSET @FirstRec Rows  
			FETCH NEXT @PageSize ROWS ONLY;  
		END
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

