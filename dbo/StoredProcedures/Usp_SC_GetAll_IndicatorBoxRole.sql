
CREATE PROCEDURE [Usp_SC_GetAll_IndicatorBoxRole]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 07-02-2023
-- Description:	Get IndicatorBox Role
-- =============================================
@Email AS VARCHAR(250) = NULL,
@ClientID AS INT = NULL
AS
BEGIN
SELECT [IndicatorBoxRoleTxnID] 
      ,[ClientID]
      ,[Email]
      ,[IndicatorBoxRole]
      ,[IsActive]
      ,[CreatedBy]
      ,[CreatedDate]
  FROM [dbo].[IndicatorBoxRoleTxn] WITH(NOLOCK)
  WHERE Email = @Email AND ClientID = @ClientID AND IsActive = 1
END

GO

