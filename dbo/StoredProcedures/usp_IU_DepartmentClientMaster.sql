
CREATE PROCEDURE [dbo].[usp_IU_DepartmentClientMaster]
-- =============================================
-- Author		: Nikita Shah
-- Create date	: 20-01-2016
-- Description	: Insert or update DepartmentMaster for individual 
/*
	Parameters	: Exec [usp_IU_DepartmentClientMaster] 1,N'Information Technology',N'Department of Information Technology' .../Replicated from SourceAbled.usp_IU_DepartmentMaster
*/
--Revised : Brijesh, 10/06/2022, CAB 8468- Restrict Department for clients
-- =============================================
	@DepartmentID INT = 0
	,@DepartmentName VARCHAR(100) = NULL
	,@DepartmentDescription VARCHAR(250) = NULL
	,@IsActive BIT = 0
	,@IsDefault BIT = 0
	,@ClientId INT = 0
	,@Userid INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		IF(@IsDefault IS NULL)
		    SET @IsDefault = 0
		IF(@IsActive IS NULL)
		    SET @IsActive = 0
		IF(@ClientId IS NULL)
		    SET @ClientId = 0
		IF(@Userid IS NULL)
		    SET @Userid = 0
		
		IF (@DepartmentName <> '' AND @DepartmentName IS NOT NULL)
			BEGIN
				IF (@DepartmentID=0)
					BEGIN
						SET @DepartmentID = (SELECT DEPARTMENTID FROM DepartmentMaster WITH (NOLOCK) WHERE LTRIM(RTRIM(DEPARTMENTNAME)) = LTRIM(RTRIM(@DepartmentName)));
						IF (ISNULL(@DepartmentID,0) = 0)
							BEGIN
								INSERT INTO [dbo].DepartmentMaster (
									DepartmentName
									,DepartmentDescription
									,IsActive
									,IsDefault
									)
								VALUES (
									 RTRIM(LTRIM(@DepartmentName))
									,RTRIM(LTRIM(@DepartmentDescription))
									,@IsActive
									,@IsDefault
									)
								SET @DepartmentID = IDENT_CURRENT('DepartmentMaster')
							END

						IF(ISNULL(@ClientId,0) <> 0  AND ISNULL(@DepartmentID,0) <> 0)
							BEGIN
								INSERT INTO [dbo].DepartmentClientTxn (
									DepartmentID
									,ClientID
									,CreatedBy
									,IsActive
									,DepartmentDescription
									)
								VALUES (
									 @DepartmentID
									,@ClientId
									,@Userid
									,@IsActive
									,RTRIM(LTRIM(@DepartmentDescription))
									)
							END;
					END
				ELSE
					BEGIN
						IF (@ClientId = 0 )
							BEGIN
								UPDATE [dbo].DepartmentMaster
								SET DepartmentName = RTRIM(LTRIM(@DepartmentName))
									,DepartmentDescription = RTRIM(LTRIM(@DepartmentDescription))
									,IsActive = @IsActive
									,IsDefault = @IsDefault
								WHERE DepartmentID = @DepartmentID
							END
						ELSE
							BEGIN
							--in case of edit, when the department is not being used by any other client,update same entry otherwise create a new entry for department 
								IF EXISTS (
										SELECT 1 
										FROM DepartmentClientTxn dct WITH (NOLOCK) 
										INNER JOIN DepartmentMaster dm WITH (NOLOCK) ON dct.DepartmentID = dm.DepartmentID 
										WHERE dm.DepartmentID = @DepartmentID and dct.ClientID <> @ClientId and dm.DepartmentName <> @DepartmentName
										)
									BEGIN
										INSERT INTO [dbo].DepartmentMaster (
											DepartmentName
											,DepartmentDescription
											,IsActive
											,IsDefault
											)
										VALUES (
											 RTRIM(LTRIM(@DepartmentName))
											,RTRIM(LTRIM(@DepartmentDescription))
											,@IsActive
											,@IsDefault
											)
										DECLARE @NewDepartmentID INT = IDENT_CURRENT('DepartmentMaster')

										UPDATE [dbo].DepartmentClientTxn SET 
										IsActive = @IsActive 
										,ModifiedBy = @Userid 
										,ModifiedDate = getdate()
										,DepartmentID = @NewDepartmentID
										,DepartmentDescription = RTRIM(LTRIM(@DepartmentDescription))
										WHERE DepartmentID = @DepartmentID AND ClientID = @ClientId
						
										EXEC usp_IU_DepartmentDetailsInAllTables @DepartmentID,@NewDepartmentID,@ClientId,@Userid

									END
								ELSE
									BEGIN
										UPDATE [dbo].DepartmentMaster
										SET DepartmentName = RTRIM(LTRIM(@DepartmentName))
											,DepartmentDescription = RTRIM(LTRIM(@DepartmentDescription))
											,IsActive = @IsActive
											,IsDefault = @IsDefault
										WHERE DepartmentID = @DepartmentID

										UPDATE [dbo].DepartmentClientTxn SET 
										IsActive = @IsActive 
										,ModifiedBy = @Userid 
										,ModifiedDate = getdate()
										,DepartmentDescription = RTRIM(LTRIM(@DepartmentDescription))
										WHERE DepartmentID = @DepartmentID AND ClientID = @ClientId
									END

							END
					END
			END

		SELECT @DepartmentID;

		 ---========================================
			 --move Department to HealthWorks
			 ---========================================
			 IF(@DepartmentID>0)
				BEGIN
					DECLARE @IsLinked BIT
						,@LinkedServerName NVARCHAR(100)  
						,@DatabaseName NVARCHAR(100)
						,@TalentChannelID INT = 0
						,@query NVARCHAR(MAX)=''
						,@LinkID VARCHAR(36)
						,@ClientLinkID VARCHAR(36)
						
					EXEC dbo.Usp_SC_LinkedServer_Existence  
						@TalentChannelID = @TalentChannelID,
						@IsLinked = @IsLinked OUTPUT,  
						@LinkedServerName = @LinkedServerName OUTPUT,  
						@DatabaseName = @DatabaseName OUTPUT,  
						@StoredProcedureName = 'Beta_usp_LinkedServer_IU_DepartmentMaster';
				
					IF(ISNULL(@IsLinked,0)=1)
						BEGIN

							SELECT @LinkID=LinkID FROM DepartmentMaster CMM WITH(NOLOCK) WHERE DepartmentID=@DepartmentID
							SELECT @ClientLinkID=LinkID FROM ClientMaster CM WITH(NOLOCK) WHERE ClientID=@ClientID
														
							IF(@LinkID IS NULL)
								BEGIN
									SET @LinkID=NEWID()
									UPDATE DepartmentMaster SET LinkID=@LinkID WHERE DepartmentID=@DepartmentID
								END
								
							SET @query = '
							EXEC [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].Beta_usp_LinkedServer_IU_DepartmentMaster
								@LinkID = @LinkID,
								@ClientLinkID = @ClientLinkID,
								,@DepartmentName=@DepartmentName
								,@DepartmentDescription=@DepartmentDescription
								,@IsActive=@IsActive
								,@IsDefault=@IsDefault'

								

								
							-- Print the dynamic SQL
							--PRINT @query

							-- Execute the dynamic SQL
							EXEC sp_executesql @query, N'@LinkID VARCHAR(36),@ClientLinkID VARCHAR(36),@DepartmentName VARCHAR(100),@DepartmentDescription VARCHAR(250),@IsActive BIT,@IsDefault BIT',
								@LinkID,@ClientLinkID,@DepartmentName ,@DepartmentDescription,@IsActive,@IsDefault

						END
				END

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

