
CREATE PROCEDURE [Usp_GetAll_Remaining_ProfileFromAttachment]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 22/03/2018
	-- Description	: Get All Record for remaining for profile created
	--Parameters	: Exec [Usp_GetAll_Remaining_ProfileFromAttachment] 
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM ProfileCreationFromAttachmentEmailRcvSvr  WITH(NOLOCK) WHERE CandidateID=0  
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT 
			am.ProfileCreationID,am.EmailReceiveFromSvcID,ersm.EmailSubject,att.AttachmentName,att.EmailReceiveFromSvcAttachmentID
			,COUNT(0) over() AS TotalCount
			FROM ProfileCreationFromAttachmentEmailRcvSvr  AM WITH(NOLOCK)
			INNER JOIN EmailReceiveFromSvcMaster ERSM WITH(NOLOCK)
				ON Am.EmailReceiveFromSvcID=ERSM.EmailReceiveFromSvcID
			INNER JOIN EmailReceiveFromSvcAttachment att WITH(NOLOCK)
				ON att.EmailReceiveFromSvcID=am.EmailReceiveFromSvcID
		WHERE CandidateID=0 
		ORDER BY ProfileCreationID DESC 
		Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);

		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

