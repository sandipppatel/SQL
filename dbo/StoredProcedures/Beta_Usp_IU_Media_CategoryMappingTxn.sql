
CREATE PROCEDURE [Beta_Usp_IU_Media_CategoryMappingTxn] 
-- =============================================
	-- Author :Apeksha Patel
	-- Create date	: 12-Aug-2019
	--Description :	Insert/update Category mapping txn
-- =============================================
(
@MediaMasterID INT = 0
,@CategoryIDs VARCHAR(MAX) = NULL

)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
    
    DECLARE @tblMediaCategoryMapping TABLE(rowId INT,MediaCategoryID INT)

 IF(@CategoryIDs is not null or @CategoryIDs!='')
	BEGIN
		INSERT INTO @tblMediaCategoryMapping
			SELECT * FROM DelimitedSplit8K(@CategoryIDs, ',')

		DELETE FROM MediaCategoryMappingTxn WHERE MediaMasterID=@MediaMasterID
			AND MediaCategoryID NOT IN (SELECT MediaCategoryID FROM @tblMediaCategoryMapping)
		
		INSERT INTO MediaCategoryMappingTxn(MediaMasterID,MediaCategoryID)
            SELECT @MediaMasterID,MediaCategoryID 
				FROM @tblMediaCategoryMapping 
			WHERE MediaCategoryID NOT IN
				(SELECT MediaCategoryID FROM MediaCategoryMappingTxn WHERE MediaMasterID=@MediaMasterID)
	END;

	SET NOCOUNT OFF;
	--select * from MediaCategoryMappingTxn
    --SELECT 1 AS SUCCESS
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

