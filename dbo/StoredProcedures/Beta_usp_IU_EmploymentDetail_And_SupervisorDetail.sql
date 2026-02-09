CREATE PROCEDURE [Beta_usp_IU_EmploymentDetail_And_SupervisorDetail] 
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 03/19/2019
-- Description	: insert employment Supervisor and Work Details through service email sedn
-- Parameters	: Exec [Beta_usp_IU_EmploymentDetail_And_SupervisorDetail] 1					
-- =============================================
 
@EmploymentOATXNID	INT=0
,@ConsultantWorkEmail VARCHAR(255)=NULL
,@ConsultantWorkPhone VARCHAR(20)=NULL
,@ConsultantWorkFax  VARCHAR(20)=NULL
-- Parameters for dbo.EmploymentSupervisorDetail Table
,@SupervisorName VARCHAR(100) = NULL
,@SupervisorEmail VARCHAR(255)= NULL
,@SupervisorWorkPhone VARCHAR(20)=NULL
,@SupervisorFax VARCHAR(20)=NULL
,@SupervisorLocation VARCHAR(200)=NULL
,@SupervisorLocationAddress2 VARCHAR(200)=NULL
,@SupervisorZIPCode VARCHAR(20)=NULL
,@SupervisorZIPCodeID INT=0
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
	IF @ConsultantWorkPhone IS NOT  NULL
		BEGIN
			SET @ConsultantWorkPhone=REPLACE(@ConsultantWorkPhone,'-','')
		END
	IF @ConsultantWorkFax IS NOT  NULL
		BEGIN
			SET @ConsultantWorkFax=REPLACE(@ConsultantWorkFax,'-','')
		END
	
	DECLARE @CompanyID INT
	SELECT @CompanyID=CompanyID FROM EmploymentOfferAcceptedTXN WITH(NOLOCK)
	WHERE EmploymentOATXNID=@EmploymentOATXNID
	 
	IF (@EmploymentOATXNID>0 AND @CompanyID>0)
		BEGIN		
			----===================================================================================================
			/* ----- Insert into EmploymentDetail Table    ---- */
			DECLARE @AddressID INT =NULL			
			IF ((@ConsultantWorkEmail IS NOT NULL AND @ConsultantWorkEmail <> '')
					OR(@ConsultantWorkPhone IS NOT NULL AND @ConsultantWorkPhone  <> '')
					OR(@ConsultantWorkFax IS NOT NULL AND @ConsultantWorkFax <> '')) 									 
				BEGIN			   	
					IF(NOT EXISTS(SELECT 1 FROM dbo.[EmploymentDetail] WITH (NOLOCK) 
							WHERE  EmploymentOATXNID = @EmploymentOATXNID))
						BEGIN   ------------  Insert 
							INSERT INTO [dbo].[EmploymentDetail]
								([EmploymentOATXNID]
								,[WorkEmail]
								,[WorkPhone]
								,[WorkFax]
								,[AddressID]
								,[CompanyID])
							VALUES
								(@EmploymentOATXNID
								,RTRIM(LTRIM(@ConsultantWorkEmail))
								,RTRIM(LTRIM(@ConsultantWorkPhone))
								,RTRIM(LTRIM(@ConsultantWorkFax))
								,@AddressID
								,@CompanyID)
						END
					ELSE
						BEGIN    ------------  Update 
							UPDATE [dbo].[EmploymentDetail]
							   SET [WorkEmail] = RTRIM(LTRIM(@ConsultantWorkEmail))
								  ,[WorkPhone] = RTRIM(LTRIM(@ConsultantWorkPhone))
								  ,[WorkFax] = RTRIM(LTRIM(@ConsultantWorkFax))								  
							 WHERE [EmploymentOATXNID] = @EmploymentOATXNID AND CompanyID=@CompanyID
						END						
				END
			ELSE
				BEGIN
					UPDATE [dbo].[EmploymentDetail]
						SET [WorkEmail] = RTRIM(LTRIM(@ConsultantWorkEmail))
						,[WorkPhone] = RTRIM(LTRIM(@ConsultantWorkPhone))
						,[WorkFax] = RTRIM(LTRIM(@ConsultantWorkFax))								  
					WHERE [EmploymentOATXNID] = @EmploymentOATXNID AND CompanyID=@CompanyID
				END
			
			----===================================================================================================

	 		
			----===================================================================================================	
 			/* ----- Insert into dbo.EmploymentSupervisorDetail  Table    ---- */
			DECLARE @ESD_AddressID INT =NULL
			SELECT @ESD_AddressID = AddressID FROM dbo.EmploymentSupervisorDetail WITH(NOLOCK)
						WHERE EmploymentOATXNID = @EmploymentOATXNID AND CompanyID=@CompanyID
			IF @ESD_AddressID=0
				BEGIN
					SET @ESD_AddressID=NULL
				END

			IF ((@SupervisorLocation IS NOT NULL AND @SupervisorLocation <> '')
				 OR (@SupervisorZIPCode IS NOT NULL AND @SupervisorZIPCode <> ''))
				BEGIN
					 IF(@SupervisorZIPCodeID= 0)
						BEGIN		
							SELECT TOP 1 @SupervisorZIPCodeID = ZIPCodeID FROM ZIPCodeMaster WITH (NOLOCK) 
								WHERE  ZIPCode = RTRIM(LTRIM(@SupervisorZIPCode)) 		
						END
						   IF (@ESD_AddressID IS NULL  AND @SupervisorZIPCodeID > 0)
 							   BEGIN
								   INSERT INTO [dbo].[AddressMaster](Address1,Address2,ZIPCodeID,CompanyID)
								   VALUES ( RTRIM(LTRIM(@SupervisorLocation)),RTRIM(LTRIM(@SupervisorLocationAddress2)),@SupervisorZIPCodeID,@CompanyID) 
							
								   SET @ESD_AddressID=IDENT_CURRENT('AddressMaster') 							
							   END
					ELSE
						BEGIN
							UPDATE [dbo].[AddressMaster] 
								SET Address1 = RTRIM(LTRIM(@SupervisorLocation)) 
									,Address2 = RTRIM(LTRIM(@SupervisorLocationAddress2)) 
									,ZIPCodeID = @SupervisorZIPCodeID
							WHERE  AddressID = @ESD_AddressID 
								AND CompanyID=@CompanyID 
								AND @SupervisorZIPCodeID > 0					
						END
				END			
			IF ((@SupervisorName IS NOT NULL AND @SupervisorName <> '')
					OR(@SupervisorEmail IS NOT NULL AND @SupervisorEmail  <> '')
					OR(@SupervisorWorkPhone IS NOT NULL AND @SupervisorWorkPhone  <> '') 
					OR(@SupervisorFax IS NOT NULL AND @SupervisorFax  <> ''))
				BEGIN			
					IF(NOT EXISTS(SELECT 1 FROM dbo.EmploymentSupervisorDetail WITH (NOLOCK) 
							WHERE  EmploymentOATXNID = @EmploymentOATXNID AND CompanyID=@CompanyID)) 
						BEGIN   ------------  Insert 						
							INSERT INTO  [dbo].[EmploymentSupervisorDetail]
								([EmploymentOATXNID]
								,[SupervisorName]
								,[SupervisorEmail]
								,[SupervisorWorkPhone]
								,[SupervisorFax]
								,[AddressID]
								,[CompanyID])
							VALUES
								(@EmploymentOATXNID 
								,RTRIM(LTRIM(@SupervisorName ))
								,RTRIM(LTRIM(@SupervisorEmail))
								,RTRIM(LTRIM(@SupervisorWorkPhone ))
								,RTRIM(LTRIM(@SupervisorFax ))
								,@ESD_AddressID
								,@CompanyID)					
						END
					ELSE	
						BEGIN  ---------   Update
							UPDATE  [dbo].[EmploymentSupervisorDetail]
								SET [SupervisorName] = RTRIM(LTRIM(@SupervisorName ))
								,[SupervisorEmail] = RTRIM(LTRIM(@SupervisorEmail ))
								,[SupervisorWorkPhone] = RTRIM(LTRIM(@SupervisorWorkPhone ))
								,[SupervisorFax] = RTRIM(LTRIM(@SupervisorFax ))
								,[AddressID] = @ESD_AddressID 
							WHERE [EmploymentOATXNID] = @EmploymentOATXNID AND CompanyID=@CompanyID
						END
				END
			------ END EmploymentSupervisorDetail =====================================================
			
		END	
	SELECT @EmploymentOATXNID	
	END TRY       
		BEGIN CATCH
			EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

