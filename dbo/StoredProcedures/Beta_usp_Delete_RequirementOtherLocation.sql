

-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 10/10/2017
-- Description: Delete Other location of requirement
-- Parameters	:	Exec [usp_Delete_RequirementOtherLocation] 0, TestAdd1, 30703, 1, 28316, 'testcode','testcomment'
-- =============================================
CREATE PROCEDURE [Beta_usp_Delete_RequirementOtherLocation]

@CompanyID TINYINT=NULL
,@OtherLocationID INT = 0

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		DECLARE @ID INT = 0 ;
	 	SELECT @ID=AddressID 
			FROM RequirementOtherLocation WITH(NOLOCK) 
				WHERE RequirementOtherLocationID= @OtherLocationID AND CompanyID=@CompanyID
		DELETE FROM RequirementOtherLocation WHERE RequirementOtherLocationID = @OtherLocationID
		DELETE FROM AddressMaster WHERE AddressID = @ID
		
		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

