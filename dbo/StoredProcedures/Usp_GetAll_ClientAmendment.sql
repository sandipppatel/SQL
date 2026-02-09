





CREATE PROCEDURE [Usp_GetAll_ClientAmendment]
	/*
Author		: Sandip Patel.
Created On	: 09/11/2017
Description	: Client Amendment Details view
Parameters	:
			EXEC  [dbo].[Usp_GetAll_ClientAmendment]
				@ClientID=1,
				
				
EXEC  [dbo].[Usp_GetAll_ClientAmendment]
				@PageNo  = 3
				,@PageSize  = 2
				,@ClientID=115	
*/
	 @PageNo INT = 1
	,@PageSize INT = 0
	,@ClientID int =null
	
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON


		DECLARE @firstRecord INT

		IF(@PageSize=0)
		BEGIN
		   SELECT @PageSize=count(0) from [ClientAmendment]
		END

		SET @firstRecord = (@pageNo - 1) * @pageSize

 
				SELECT [ClientAmendmentID]
					 ,[ClientID]
					 ,[AmendmentName]
					 ,[Details]
					 ,[EffectiveDate]
					 ,[RequestedBy]
					 ,[RequestedReceiveDate]
					 ,[CreatedBy]
					 ,[CreatedDate]
					 ,[ModifiedBy]
					 ,[ModifiedDate]
					 ,Count(1)Over() as TotalCount	
					 ,DocumentName = (Select top 1 DocumentName from [ClientAmendmentDocument] CAD Where CAD.ClientAmendmentID = CA.ClientAmendmentID)
					 ,ClientAmendmentDocumentID = (Select top 1 ClientAmendmentDocumentID from [ClientAmendmentDocument] CAD Where CAD.ClientAmendmentID = CA.ClientAmendmentID)
					 ,UserName = (SELECT DisplayUserName FROM UserMaster UM WITH(NOLOCK) WHERE UM.UserID = CA.CreatedBy)
				  FROM [dbo].[ClientAmendment] CA WITH(NOLOCK)
				  WHERE ClientID = @ClientID
			 ORDER BY [ClientAmendmentID] ASC Offset @firstRecord rows
				    FETCH NEXT @pageSize rows ONLY;
 
				--SELECT [ClientAmendmentDocumentID]
				--	 ,CA.[ClientAmendmentID]
				--	 ,[DocumentName]
				--	 ,[DocumentContent]
				--	 ,[DocumentExtension]
				--	 ,[DocumentType]
				--	 ,CAD.[CreatedBy]
				--	 ,CAD.[CreatedDate]
				--  FROM [dbo].[ClientAmendmentDocument] CAD WITH(NOLOCK) 
				--		  INNER JOIN [dbo].[ClientAmendment] CA WITH(NOLOCK) ON CA.ClientAmendmentID = CAD.ClientAmendmentID
				--		  WHERE CA.ClientID=@ClientID
				--	 ORDER BY [ClientAmendmentID] ASC Offset @firstRecord rows
				--	 FETCH NEXT @pageSize rows ONLY;
		

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

