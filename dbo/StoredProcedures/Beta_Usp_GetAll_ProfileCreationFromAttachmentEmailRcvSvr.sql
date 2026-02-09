CREATE PROCEDURE [Beta_Usp_GetAll_ProfileCreationFromAttachmentEmailRcvSvr]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 19-Aug-2020
	-- Description	: Get All Record of dbo.ProfileCreationFromAttachmentEmailRcvSvr
	--Parameters	: Exec [Beta_Usp_GetAll_ProfileCreationFromAttachmentEmailRcvSvr] 1,50
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 50
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM ProfileCreationFromAttachmentEmailRcvSvr WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT ProfileCreationID
			,er.EmailReceiveFromSvcID
			,IsProfileCreated
			,EmailReceiveFromSvcAttachmentID
		FROM ProfileCreationFromAttachmentEmailRcvSvr er WITH (NOLOCK)
		INNER JOIN EmailReceiveFromSvcAttachment EA WITH (NOLOCK)
			on EA.EmailReceiveFromSvcID=er.EmailReceiveFromSvcID
		where IsProfileCreated = 0  and ea.DocumentExtension IN ('.docx','.doc','.pdf','.txt')
		ORDER BY ProfileCreationID desc Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

