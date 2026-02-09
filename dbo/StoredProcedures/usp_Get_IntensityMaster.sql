CREATE PROCEDURE [usp_Get_IntensityMaster]
	-- =============================================
	-- Author		: Nehal
	-- Create date	: 18-01-2016
	-- Description	: Intensity Master for individual IntensityID
	-- Parameters	: Exec [Usp_Get_IntensityMaster] @IntensityID = 1
	-- =============================================
	@IntensityMasterID INT = 0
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
		WHERE IntensityMasterID = @IntensityMasterID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

