

CREATE PROCEDURE [Beta_usp_Get_IntensityMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Intensity Master for individual IntensityID
	-- Parameters	: Exec [Usp_Get_IntensityMaster] @IntensityID = 1
	-- =============================================
	@CompanyID tinyint=1
	,@IntensityMasterID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT 
			IntensityMasterID,
			IntensityLevel,
			IntensityDescription,
			IntensityColor,
			IM.IntensityTypeID,
			IT.IntensityTypeText
		FROM IntensityMaster IM WITH (NOLOCK)
			INNER JOIN IntensityType IT WITH (NOLOCK) ON IM.IntensityTypeID = IT.IntensityTypeID
		WHERE im.CompanyID=@CompanyID
			AND	 IntensityMasterID = @IntensityMasterID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

