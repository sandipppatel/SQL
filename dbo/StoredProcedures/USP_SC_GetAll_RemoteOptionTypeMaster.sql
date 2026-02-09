
CREATE PROCEDURE [USP_SC_GetAll_RemoteOptionTypeMaster]
-- =============================================
-- Author:		Sunil Patel
-- Create date: 18th April 2022
-- Description: Get all RemoteOptionTypeMaster list
-- EXEC USP_SC_GetAll_RemoteOptionTypeMaster

-- Revised History:
--  Name : Sunil Patel
--	Date : 05/09/2022
--	DESC : use 'DisplayCaption' instead of description

-- =============================================
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	  SELECT 
      [RemoteOptionTypeID],
	  [DisplayCaption]	As Description
	  FROM [RemoteOptionTypeMaster] WITH(NOLOCK)
	  WHERE ISNULL(DisplayCaption,'')<>''
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

