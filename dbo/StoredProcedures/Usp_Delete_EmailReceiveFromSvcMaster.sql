-- =============================================
-- Author:		Haresh Kyada
-- Create date: 06-12-2015
-- Description: Get Usp_Delete_EmailReceiveFromSvcMaster
-- Parameters	:	Exec [Usp_Delete_EmailReceiveFromSvcMaster]  1
-- =============================================
CREATE PROCEDURE [Usp_Delete_EmailReceiveFromSvcMaster]
	@EmailReceiveFromSvcIDs varchar(2000)=null	
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	DELETE FROM ProfileCreationFromEmailRcvSvr WHERE EmailReceiveFromSvcID IN (SELECT ITEM FROM DelimitedSplit8K(@EmailReceiveFromSvcIDs,','))
	
	DELETE FROM EmailReceiveFromSvcACKFlag WHERE EmailReceiveFromSvcID IN (SELECT ITEM FROM DelimitedSplit8K(@EmailReceiveFromSvcIDs,','))
	
	DELETE FROM EmailReceiveFromSvcAttachment WHERE EmailReceiveFromSvcID IN (SELECT ITEM FROM DelimitedSplit8K(@EmailReceiveFromSvcIDs,','))
	
	DELETE FROM EmailReceiveFromSvcBCC	WHERE EmailReceiveFromSvcID IN (SELECT ITEM FROM DelimitedSplit8K(@EmailReceiveFromSvcIDs,','))
	
	DELETE FROM EmailReceiveFromSvcCandidate		WHERE EmailReceiveFromSvcID IN (SELECT ITEM FROM DelimitedSplit8K(@EmailReceiveFromSvcIDs,','))
	
	DELETE FROM EmailReceiveFromSvcCC			WHERE EmailReceiveFromSvcID IN (SELECT ITEM FROM DelimitedSplit8K(@EmailReceiveFromSvcIDs,','))
	
	DELETE FROM EmailReceiveFromSvcProcessFlag	WHERE EmailReceiveFromSvcID IN (SELECT ITEM FROM DelimitedSplit8K(@EmailReceiveFromSvcIDs,','))
	
	DELETE FROM EmailReceiveFromSvcRequirement	WHERE EmailReceiveFromSvcID IN (SELECT ITEM FROM DelimitedSplit8K(@EmailReceiveFromSvcIDs,','))
	
	DELETE FROM EmailReceiveFromSvcTextBody		WHERE EmailReceiveFromSvcID IN (SELECT ITEM FROM DelimitedSplit8K(@EmailReceiveFromSvcIDs,','))
	
	DELETE FROM EmailReceiveFromSvcTitle			WHERE EmailReceiveFromSvcID IN (SELECT ITEM FROM DelimitedSplit8K(@EmailReceiveFromSvcIDs,','))

	DELETE FROM EmailReceiveFromSvcVendor		WHERE EmailReceiveFromSvcID IN (SELECT ITEM FROM DelimitedSplit8K(@EmailReceiveFromSvcIDs,','))

	DELETE FROM EmailSendReceiveTxn				WHERE EmailReceiveFromSvcID IN (SELECT ITEM FROM DelimitedSplit8K(@EmailReceiveFromSvcIDs,','))

	DELETE FROM EmailReceiveFromSvcMaster		WHERE EmailReceiveFromSvcID IN (SELECT ITEM FROM DelimitedSplit8K(@EmailReceiveFromSvcIDs,','))
	
	
		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

