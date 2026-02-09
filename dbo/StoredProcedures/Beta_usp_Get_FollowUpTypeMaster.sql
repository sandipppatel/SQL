

CREATE PROCEDURE [Beta_usp_Get_FollowUpTypeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-14-2019
	-- Description	: FollowUpTypeMaster for individual 
	--Parameters	: Exec [Usp_Get_FollowUpTypeMaster]
	-- =============================================
	@CompanyID tinyint=1
	,@FollowUpTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT FollowUpTypeID
			,FollowUpTypeText
			,FollowUpStageID
			,CompanyID
		FROM FollowUpTypeMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 FollowUpTypeID = @FollowUpTypeID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

