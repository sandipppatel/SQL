
CREATE PROCEDURE [Usp_GetAll_CompanyNotes]
-- =============================================
-- Author		: Apeksha Patel
-- Create date	: 29-Nov-2019
-- Description	: Get All Company notes by companyid
--Parameters	: Exec [Usp_GetAll_CompanyNotes] 2,3074
-- =============================================
@CompanyId INT  = 0,
@CompanyContactTxnID INT = 0

AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY
		  IF (@CompanyId > 0  AND @CompanyId IS NOT NULL) AND (@CompanyContactTxnID > 0 AND @CompanyContactTxnID IS NOT NULL)
		  BEGIN
		
		  SELECT 
			CN.CompanyNotesID
			,CN.CompanyID
			,CN.Notes
			,CN.CreatedBy
			, CN.CreatedDate
			,UM.DisplayUserName  AS CreatedByName
			,COUNT(1) OVER() AS TotalCount
			,(
                 SELECT COUNT(1)
                 FROM CompanyNotesFileTxn  WITH (NOLOCK)
                 WHERE CompanyNotesID = CN.CompanyNotesID AND IsActive = 1
             ) AS TotalFiles
			 ,CN.CompanyContactTxnID
			FROM CompanyNotes CN WITH(NOLOCK)
			INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = CN.CreatedBy
			WHERE CN.CompanyID = @CompanyId AND CN.CompanyContactTxnID = @CompanyContactTxnID
			ORDER BY CN.CreatedDate DESC
	      END;

		  ELSE
		  BEGIN
		   SELECT 
			CN.CompanyNotesID
			,CN.CompanyID
			,CN.Notes
			,CN.CreatedBy
			, CN.CreatedDate
			,UM.DisplayUserName  AS CreatedByName
			,COUNT(1) OVER() AS TotalCount
			,(
                 SELECT COUNT(1)
                 FROM CompanyNotesFileTxn  WITH (NOLOCK)
                 WHERE CompanyNotesID = CN.CompanyNotesID AND IsActive = 1
             ) AS TotalFiles
			FROM CompanyNotes CN WITH(NOLOCK)
			LEFT JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = CN.CreatedBy
			WHERE CN.CompanyID = @CompanyId AND CN.CompanyContactTxnID = 0
			ORDER BY CN.CreatedDate DESC
		  END;
			
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

