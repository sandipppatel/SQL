
CREATE PROCEDURE [Usp_IU_EmploymentDetail_And_SupervisorDetail]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 15-09-2017
-- Description	: Insert/update EmploymentDetail And SupervisorDetail by consultans
-- Parameters	: Exec [Usp_IU_EmploymentDetail_And_SupervisorDetail] 
-- =============================================
 
@EmploymentOATXNID	int =0
,@WorkEmail varchar(255) = NULL
,@WorkPhone varchar(20)= NULL
,@WorkFax  varchar(20)= NULL
,@SupervisorName varchar(100) = NULL
,@SupervisorEmail varchar(255)= NULL
,@SupervisorWorkPhone varchar(20)=NULL
,@SupervisorFax varchar(20)= NULL
,@ESD_Address1 varchar(200)= NULL
,@ESD_ZipCode nvarchar(15)= NULL
,@ESD_ZipCodeID INT = 0
AS
BEGIN
	BEGIN TRY
	
	SET NOCOUNT ON;

	IF @SupervisorWorkPhone  IS NOT NULL
		BEGIN
			SET @SupervisorWorkPhone=REPLACE(@SupervisorWorkPhone,'-','')
		END
	IF @SupervisorFax IS NOT  NULL
		BEGIN
			SET @SupervisorFax=REPLACE(@SupervisorFax,'-','')
		END
	IF @WorkPhone IS NOT  NULL
		BEGIN
			SET @WorkPhone=REPLACE(@WorkPhone,'-','')
		END
	IF @WorkFax IS NOT  NULL
		BEGIN
			SET @WorkFax=REPLACE(@WorkFax,'-','')
		END
	
	
	 IF (@EmploymentOATXNID<>0)
		BEGIN			
			IF(NOT EXISTS(SELECT 1 FROM dbo.[EmploymentDetail] WITH (NOLOCK) WHERE  EmploymentOATXNID = @EmploymentOATXNID)) 
				BEGIN   ------------  Insert 
					INSERT INTO [dbo].[EmploymentDetail]
						([EmploymentOATXNID]
						,[WorkEmail]
						,[WorkPhone]
						,[WorkFax]
						,[AddressID])
					VALUES
						(@EmploymentOATXNID
						,RTRIM(LTRIM(@WorkEmail))
						,RTRIM(LTRIM(@WorkPhone))
						,RTRIM(LTRIM(@WorkFax))
						,NULL)
					END
			ELSE
				BEGIN    ------------  Update 
					UPDATE [dbo].[EmploymentDetail]
						SET [WorkEmail] = RTRIM(LTRIM(@WorkEmail))
							,[WorkPhone] = RTRIM(LTRIM(@WorkPhone))
							,[WorkFax] = RTRIM(LTRIM(@WorkFax))									  
					WHERE [EmploymentOATXNID] = @EmploymentOATXNID
				END						
		
		---=====================================
 		
		/* ----- Insert into dbo.EmploymentSupervisorDetail  Table    ---- */
			DECLARE @AID INT
			SET @AID = NULL
			DECLARE @ESD_AddressID  int =null
		
			IF (@ESD_ZipCode is not null and @ESD_ZipCode  <> '')
				BEGIN
					IF EXISTS (SELECT  1  FROM dbo.EmploymentSupervisorDetail WITH(NOLOCK)WHERE EmploymentOATXNID = @EmploymentOATXNID)
						BEGIN
							SELECT @ESD_AddressID = AddressID FROM dbo.EmploymentSupervisorDetail WITH(NOLOCK)WHERE EmploymentOATXNID = @EmploymentOATXNID
						END
					--add/update addressmaster
					EXEC dbo.usp_IU_AddressMaster 
							@ESD_Address1
							,NULL
							,@ESD_ZipCode
							,@ESD_ZipCodeID
							,@ESD_AddressID
							,@AID output
								
					IF (@ESD_AddressID IS NULL)
						BEGIN
							SET @ESD_AddressID = @AID
						END
				END
						
		 		
			IF(NOT EXISTS(Select 1 From dbo.EmploymentSupervisorDetail WITH (NOLOCK) WHERE   EmploymentOATXNID = @EmploymentOATXNID)) 
				BEGIN   ------------  Insert 						
					INSERT INTO  [dbo].[EmploymentSupervisorDetail]
						([EmploymentOATXNID]
						,[SupervisorName]
						,[SupervisorEmail]
						,[SupervisorWorkPhone]
						,[SupervisorFax]
						,[AddressID])
					VALUES
						(@EmploymentOATXNID 
						,RTRIM(LTRIM(@SupervisorName ))
						,RTRIM(LTRIM(@SupervisorEmail))
						,RTRIM(LTRIM(@SupervisorWorkPhone ))
						,RTRIM(LTRIM(@SupervisorFax ))
						,@ESD_AddressID)					
				END
			ELSE	
				BEGIN  ---------   Update
					UPDATE  [dbo].[EmploymentSupervisorDetail]
						SET [SupervisorName] = RTRIM(LTRIM(@SupervisorName ))
							,[SupervisorEmail] = RTRIM(LTRIM(@SupervisorEmail ))
							,[SupervisorWorkPhone] = RTRIM(LTRIM(@SupervisorWorkPhone ))
							,[SupervisorFax] = RTRIM(LTRIM(@SupervisorFax ))
							,[AddressID] = @ESD_AddressID 
						WHERE [EmploymentOATXNID] = @EmploymentOATXNID 
				END			
		END	
		 
     SELECT @EmploymentOATXNID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

