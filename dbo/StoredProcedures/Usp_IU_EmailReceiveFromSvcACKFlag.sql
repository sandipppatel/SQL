CREATE PROCEDURE [Usp_IU_EmailReceiveFromSvcACKFlag]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 07-12-2015
-- Description	: [Usp_IU_EmailReceiveFromSvcACKFlag] 1

-- =============================================
	  @EmailReceiveFromSvcID int =0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	IF @EmailReceiveFromSvcID<>0
	BEGIN
		IF NOT EXISTS (SELECT 1 FROM EmailReceiveFromSvcACKFlag with (nolock)
			 where EmailReceiveFromSvcID=@EmailReceiveFromSvcID)
			BEGIN
				insert into EmailReceiveFromSvcACKFlag(AcknowledgeFlag,EmailReceiveFromSvcID)
				values(1,@EmailReceiveFromSvcID)
			END
		ELSE
			BEGIN
				UPDATE  EmailReceiveFromSvcACKFlag SET AcknowledgeFlag = 1
				WHERE EmailReceiveFromSvcID=@EmailReceiveFromSvcID
			END
	END
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

