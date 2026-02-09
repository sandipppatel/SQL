CREATE PROCEDURE [Beta_Usp_IU_EmailReceiveFromSvcACKFlag]
-- =============================================
-- Author		: Sweta Rana
-- Create date	: 19-11-2018
-- Description	: [Beta_Usp_IU_EmailReceiveFromSvcACKFlag] 1

-- =============================================
	  @EmailReceiveFromSvcID int =0
	   ,@CompanyID TinyINT = 0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	IF @EmailReceiveFromSvcID<>0
	BEGIN
		IF NOT EXISTS (SELECT 1 FROM EmailReceiveFromSvcACKFlag with (nolock)
			 where EmailReceiveFromSvcID=@EmailReceiveFromSvcID and CompanyID = @CompanyID)
			BEGIN
				insert into EmailReceiveFromSvcACKFlag(AcknowledgeFlag,EmailReceiveFromSvcID, CompanyID)
				values(1,@EmailReceiveFromSvcID,@CompanyID)
			END
		ELSE
			BEGIN
				UPDATE  EmailReceiveFromSvcACKFlag SET AcknowledgeFlag = 1
				WHERE EmailReceiveFromSvcID=@EmailReceiveFromSvcID and CompanyID = @CompanyID
			END
	END
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

