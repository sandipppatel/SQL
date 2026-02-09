CREATE PROCEDURE [Beta_usp_GetAll_ProfileCreation_From_EmailReceive]
	-- =============================================
	-- Author		: Nikita Shah
	-- Create date	: 01-02-2016
	-- Description	: Get All Record of dbo.ProfileCreationFromEmailRcvSvr
	--Parameters	: Exec [Beta_usp_GetAll_ProfileCreation_From_EmailReceive] 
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
				FROM ProfileCreationFromEmailRcvSvr WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT ProfileCreationID
			,EmailReceiveFromSvcID
			,IsProfileCreated
		FROM ProfileCreationFromEmailRcvSvr WITH (NOLOCK)
		where IsProfileCreated=0

		--SELECT ProfileCreationID
		--	,EmailReceiveFromSvcID
		--	,IsProfileCreated
		--FROM ArchiveDBData.Sourcepros.ProfileCreationFromEmailRcvSvr WITH (NOLOCK)

		ORDER BY ProfileCreationID Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

