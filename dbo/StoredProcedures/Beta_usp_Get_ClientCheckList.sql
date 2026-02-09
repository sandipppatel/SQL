

CREATE PROCEDURE [Beta_usp_Get_ClientCheckList]
	-- =============================================
	-- Author: Sweta Rana
	-- Create date	: 28-3-2019
	-- Description	: Clientchecklist for individual ClientID
	--Parameters	: Exec [Beta_usp_Get_ClientCheckList]1,239
	-- =============================================
	@CompanyID TINYINT=NULL,
	@ClientID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT 
	   ctxn.CheckListProcessTXNID
      ,CheckListSubProcessID as SubProcessID
      --,Notes
      ,UserID
      ,ctxn.ClientID
	  ,cm.ClientAccountTypeID
	  ,am.ZIPCodeID
	  ,zm.ZIPCode
	  ,am.ZIPCodeID as	CheckListZIPCodeID
	  ,zm.ZIPCode as CheckListZIPCode
     -- ,ctxn.CreatedDate
      --,ctxn.CreatedBy
      --,ctxn.ModifiedDate
      --,ctxn.ModifiedBy      
      --,Answer as RadioAnswer
      --,RepliedWithOtherText
	  FROM CheckListProcessTXN ctxn
	  JOIN ClientMaster cm
	  ON 
	  ctxn.ClientID=cm.ClientID
	  JOIN ClientAddressTxn catxn
	  ON 
	  cm.ClientID=catxn.ClientID
	  JOIN AddressMaster am 
	  ON 
	  catxn.AddressID=am.AddressID
	  JOIN ZIPCodeMaster zm
	  ON 
	  am.ZIPCodeID=zm.ZIPCodeID
	  JOIN CheckListAttachment Cla
	  ON ctxn.CheckListProcessTXNID=Cla.CheckListProcessTXNID
	 Where ctxn.ClientID=@ClientID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

