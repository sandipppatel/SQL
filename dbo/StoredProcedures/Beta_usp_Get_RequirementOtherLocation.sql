

-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 10/10/2017
-- Description: GET Other location of requirement
-- Parameters	:	Exec [usp_Get_RequirementOtherLocation] 0, TestAdd1, 30703, 1, 28316, 'testcode','testcomment'
-- =============================================
CREATE PROCEDURE [Beta_usp_Get_RequirementOtherLocation]
@CompanyID TINYINT=NULL
,@OtherLocationID int = 0        
	
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		SELECT rol.RequirementOtherLocationID as RequirementOtherLocationID
			 ,rol.AddressID
			 ,OtherStatusID=rol.StatusID
			 ,rol.OtherLocationComment 
			 ,rol.ActualWorkOrderCode
			 ,rol.RequirementID
			 ,OtherZIPCodeID=am.ZIPCodeID 
			 ,OtherZIPCode=am.ZIPCode 
			 ,OtherAddress1=am.Address1
			 ,am.MainAddress
			 ,am.FullAddress			 
			 FROM RequirementOtherLocation  rol WITH(NOLOCK)
				INNER JOIN Beta_vw_AddressDetail am WITH(NOLOCK)
					ON am.AddressID=rol.AddressID					
			 WHERE RequirementOtherLocationID = @OtherLocationID	
				AND rol.CompanyID=@CompanyID
		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

