
-- =============================================
-- Author:		Sandip Patel
-- Create date: 17-11-2015
-- Description: Insert/update RequirementOtherLocation
-- Parameters	:	Exec [Usp_IU_RequirementOtherLocation] 0, TestAdd1, 30703, 1, 28316, 'testcode','testcomment'
-- =============================================
CREATE PROCEDURE [Usp_IU_RequirementOtherLocation]
	-- Add the parameters for the stored procedure here		
		@OtherLocationID int = 0        
		,@OtherAddress VARCHAR(200)=NULL
		,@OtherZIPCode NVARCHAR(15) = NULL
		,@OtherZIPCodeID INT = 0
		,@StatusID int =0 
		,@RequirementID int = 0 
		,@ActualWorkOrderCode varchar(150) = NULL
		,@OtherLocationComment varchar(500)= NULL
		,@Flag int=0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	 declare @ID int = 0 ;
	 IF(@Flag=1)
		BEGIN
			if not Exists (select 1 from RequirementOtherLocation with (nolock) where RequirementOtherLocationID= @OtherLocationID)
 				BEGIN
					If (@OtherZIPCode is not null and @OtherZIPCode <> '') 
						BEGIN
							Exec  dbo.usp_IU_AddressMaster @OtherAddress,null,@OtherZIPCode, @OtherZIPCodeID ,0,@ID output
							IF @ID <> 0 
							BEGIN
								INSERT INTO  RequirementOtherLocation(AddressID, StatusID,RequirementID,ActualWorkOrderCode, OtherLocationComment)
									VALUES(@ID, @StatusID,@RequirementID, @ActualWorkOrderCode, @OtherLocationComment)
							END
						END						
				END
			ELSE
				BEGIN
					If (@OtherZIPCode IS NOT NULL AND @OtherZIPCode <> '')
						BEGIN
							select @ID=AddressID from RequirementOtherLocation with(nolock) where RequirementOtherLocationID= @OtherLocationID
							Exec  dbo.usp_IU_AddressMaster @OtherAddress,null,@OtherZIPCode,@OtherZIPCodeID , @ID,@ID output
							Update RequirementOtherLocation 
									Set StatusID=@StatusID, ActualWorkOrderCode= @ActualWorkOrderCode, 
									OtherLocationComment = @OtherLocationComment
								Where RequirementOtherLocationID = @OtherLocationID
						END
				END	
			exec Usp_Requirement_GetOtherLocation @RequirementID		
		END
	ELSE IF(@Flag=2)
		BEGIN
			select @ID=AddressID from RequirementOtherLocation with(nolock) where RequirementOtherLocationID= @OtherLocationID
			delete from RequirementOtherLocation Where RequirementOtherLocationID = @OtherLocationID
			Delete From AddressMaster Where AddressID = @ID
			exec Usp_Requirement_GetOtherLocation @RequirementID
		END

	ELSE IF(@Flag=3)
		BEGIN
			Select rol.RequirementOtherLocationID as RequirementOtherLocationID
			 ,rol.AddressID as AddressID
			 ,rol.StatusID as OtherLocationStatusID
			 ,rol.OtherLocationComment as OtherLocationComment
			 ,rol.ActualWorkOrderCode as ActualWorkOrderCode
			 ,zm.ZIPCode as OtherLocationZipcode
			 ,zm.ZIPCodeID as OtherLocationZipcodeID
			 ,am.Address1 as OtherLocationAddress1
			 ,cm.CityName +','+sm.StateShortName+','+cnt.CountryShortName as FullAddress
			 from RequirementOtherLocation  rol with(nolock)
				inner join AddressMaster am with(nolock)
					on am.AddressID=rol.AddressID
				inner join ZIPCodeMaster zm with(nolock)
					on am.ZIPCodeID=zm.ZIPCodeID
				inner join CityMaster cm with(nolock)
					on cm.CityID=zm.CityID
				inner join StateMaster sm with(nolock)
					on sm.StateID=cm.StateID 
				inner join CountryMaster cnt with(nolock)
					on cnt.CountryID = sm.CountryID				
			 Where RequirementOtherLocationID = @OtherLocationID			
		END     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

