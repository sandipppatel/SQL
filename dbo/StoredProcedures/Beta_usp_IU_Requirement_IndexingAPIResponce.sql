
CREATE PROCEDURE [Beta_usp_IU_Requirement_IndexingAPIResponce] 
/*
	-- Author :Shailesh Desai
	-- Create date	: Dec/21/2022
	-- Description	:	Requirement Indexing Api Responce
 	
*/
@RequirementID INT = 0,
@Request varchar(2000) = NULL,
@Response varchar(2000) = NULL,
@Code varchar(50) = NULL,
@UserID INT = 0

AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON

		INSERT INTO IndexingAPITxn(Request,Response,Code,RequirementID,CreatedBy,CreatedDate)
		Values(@Request,@Response,@Code,@RequirementID,@UserID,GETDATE())

    SELECT 1 AS SUCCESS
  END TRY
  BEGIN CATCH
		EXEC uspErrorHandling
  END CATCH;
END

GO

