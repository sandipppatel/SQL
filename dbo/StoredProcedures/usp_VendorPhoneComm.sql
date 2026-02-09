CREATE PROCEDURE [usp_VendorPhoneComm]
/* 
Author		:	NIKITA
Updated ON.	:	27/08/2015
Description :	EMAIL TO VENDOR OUTBOX LISTING 
Parameter	:	exec [dbo].[usp_VendorPhoneComm] @PageNo  = 1
				@PageSize  = 10
				@VendorID  = 11--will return mail from all vendors
*/
	@PageNo INT=1,
	@PageSize INT=10 ,         
    @VendorID int=0
AS
BEGIN TRY
		 
		SET NOCOUNT ON
		
		DECLARE @firstRecord INT
		SET @firstRecord = (@pageNo - 1) * @pageSize  
		 

		Select VCTXN.VendorCallConversationTxnID
				,cc.CallSummary
				--,NULLIF(CONCAT(cc.CallSummary,' ',NULLIF(CONCAT(CC.CallConversationText,' '),' ')),'') as CallSummary  
				,VCTXN.VendorCallConversationDate
				,UM.DisplayUserName
				,RM.RequirementCode
				,COUNT(VCTXN.VendorCallConversationTxnID) OVER () AS TotalCount
		from VendorCallConversationTxn VCTXN WITH (NOLOCK)
		LEFT OUTER JOIN CallConversation CC WITH (NOLOCK) ON CC.CallConversationID=VCTXN.CallConversationID
		LEFT OUTER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID=VCTXN.UserID
--		LEFT OUTER JOIN VendorMaster VM WITH (NOLOCK) ON VM.VendorID=VCTXN.VendorID
		LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID=VCTXN.RequirementID
--		LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID=VCTXN.RequirementID
		WHERE ((VCTXN.VendorID=@VendorID AND @VendorID<>0)
				OR (@VendorID=0))
    ORDER BY VendorCallConversationDate DESC
	OFFSET @firstRecord Rows 
	Fetch Next @PageSize rows only Option (Recompile);

END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;

GO

