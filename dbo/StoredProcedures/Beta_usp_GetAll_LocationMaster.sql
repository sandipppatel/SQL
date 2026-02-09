
CREATE PROCEDURE [Beta_usp_GetAll_LocationMaster]
	-- =============================================
	-- Author		: Sandip Patel
	-- Create date	: 29-08-2016
	-- Description	: Get All Record of Location Data
	--Parameters	: Exec [Usp_GetAll_LocationMaster] @SearchString = ''
	-- =============================================
	--@PageNo INT = 1
	--,@PageSize INT = 0
	--,	
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'LocationName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		

		SELECT	 LocationID, 
				 LocationName
				
		FROM LocationMaster WITH (NOLOCK)
		END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

