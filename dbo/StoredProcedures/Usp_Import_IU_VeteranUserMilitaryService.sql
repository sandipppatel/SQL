CREATE PROCEDURE [Usp_Import_IU_VeteranUserMilitaryService]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 26-12-2016
	-- Description	: Insert or update VeteranUserMilitaryService for individual 
	-- Parameters	: Exec [Usp_Import_IU_VeteranUserMilitaryService]
	-- =============================================
	@UserID INT = 0	
	,@VeteranUserMilitaryServiceID INT = 0
	,@MilitaryInstallation varchar(150) = NULL
    ,@VeteranUserMilitaryServiceTypeID int = 0
    ,@EASAndETS varchar(150)=null
	,@ServiceToDisabilitiesID int= 0
	,@BarriersToEmployment varchar(250) = NULL	
	,@BilletTVP VeteranUserMilitaryServiceBilletType READONLY
	,@SchoolTVP VeteranUserFormalMilitarySchoolType READONLY      
	,@ProfessionalSchoolTVP VeteranUserProfessionalMilitarySchoolType READONLY
	,@CertificatesTVP VeteranUserMilitaryCertificatesType READONLY
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT = 0 
		IF @VeteranUserMilitaryServiceTypeID=0
			set @VeteranUserMilitaryServiceTypeID=null
		IF @ServiceToDisabilitiesID=0
			set @ServiceToDisabilitiesID=null
		--IF @SecurityClearanceID=0
		--	set @SecurityClearanceID=null


		IF @VeteranUserMilitaryServiceID=0 OR @VeteranUserMilitaryServiceID IS NULL
			SELECT @VeteranUserMilitaryServiceID=VeteranUserMilitaryServiceID 
				FROM VeteranUserMilitaryService WITH (NOLOCK)
				WHERE   UserID =@UserID

		 IF @UserID > 0 
			BEGIN 
				IF ( NOT EXISTS ( SELECT 1 FROM VeteranUserMilitaryService WITH (NOLOCK)
						WHERE   UserID =@UserID
						))
					BEGIN
						INSERT INTO [dbo].[VeteranUserMilitaryService]
							   ([MilitaryInstallation]
							   ,[VeteranUserMilitaryServiceTypeID]
							   ,[ServiceToDisabilitiesID]
							   ,[BarriersToEmployment]
							   ,[EASAndETS]
							   ,[UserID]							   
							   )
						 VALUES
							   (@MilitaryInstallation 
							   ,NULL 
							   ,NULL
							   ,NULL
							   ,@EASAndETS
							   ,@UserID)


						SET @VeteranUserMilitaryServiceID = IDENT_CURRENT('VeteranUserMilitaryService')

					END
				ELSE
					BEGIN
						UPDATE [dbo].[VeteranUserMilitaryService]
						   SET [MilitaryInstallation] = @MilitaryInstallation 
							  ,[VeteranUserMilitaryServiceTypeID] = NULL
							  ,[ServiceToDisabilitiesID] = NULL
							  ,[BarriersToEmployment] = NULL  
							  ,EASAndETS=@EASAndETS							  
							WHERE    UserID =@UserID
					END
				IF(@VeteranUserMilitaryServiceID <> 0)
					BEGIN
						-- tbale VeteranUserMilitaryServiceBillet
						SET IDENTITY_INSERT VeteranUserMilitaryServiceBillet ON

							DELETE VeteranUserMilitaryServiceBillet WHERE 
								VeteranUserMilitaryServiceBilletID NOT IN (SELECT VeteranUserMilitaryServiceBilletID
									FROM @BilletTVP)

							UPDATE VeteranUserMilitaryServiceBillet  
							SET VeteranUserMilitaryServiceBillet.BilletName = a.BilletName
								,VeteranUserMilitaryServiceBillet.StartLiving=a.StartLiving
								,VeteranUserMilitaryServiceBillet.EndLiving=a.EndLiving
								,VeteranUserMilitaryServiceBillet.OccupationSpecification=a.OccupationSpecification
								,VeteranUserMilitaryServiceBillet.Unit=a.Unit
								,VeteranUserMilitaryServiceBillet.BilletRank=a.BilletRank
								,VeteranUserMilitaryServiceBillet.BilletGrade=a.BilletGrade
								,VeteranUserMilitaryServiceBillet.MOSorCurrentWorkDescribe=a.MOSorCurrentWorkDescribe
								,VeteranUserMilitaryServiceBillet.BilletAccomplishment=a.BilletAccomplishment
								,VeteranUserMilitaryServiceBillet.AwardReceivedWhileBillet=a.AwardReceivedWhileBillet
						FROM @BilletTVP a where a.VeteranUserMilitaryServiceBilletID
						=VeteranUserMilitaryServiceBillet.VeteranUserMilitaryServiceBilletID

						 INSERT INTO VeteranUserMilitaryServiceBillet
								(VeteranUserMilitaryServiceBilletID,
								VeteranUserMilitaryServiceID,
								BilletName,
								StartLiving,
								EndLiving,
								OccupationSpecification,
								Unit,
								BilletRank,
								BilletGrade,
								MOSorCurrentWorkDescribe,
								BilletAccomplishment,
								AwardReceivedWhileBillet)
							SELECT VeteranUserMilitaryServiceBilletID,
								@VeteranUserMilitaryServiceID,
								BilletName,
								StartLiving,
								EndLiving,
								OccupationSpecification,
								Unit,
								BilletRank,
								BilletGrade,
								MOSorCurrentWorkDescribe,
								BilletAccomplishment,
								AwardReceivedWhileBillet 
							FROM @BilletTVP
							 where VeteranUserMilitaryServiceBilletID not in
								(SELECT VeteranUserMilitaryServiceBilletID
								 FROM VeteranUserMilitaryServiceBillet WITH(NOLOCK)
									 WHERE VeteranUserMilitaryServiceID=@VeteranUserMilitaryServiceID)
					
						
						SET IDENTITY_INSERT VeteranUserMilitaryServiceBillet OFF		

						-- table VeteranUserFormalMilitarySchool
					
						SET IDENTITY_INSERT VeteranUserFormalMilitarySchool ON

						DELETE VeteranUserFormalMilitarySchool WHERE 
								VeteranUserFormalMilitarySchoolID NOT IN (SELECT VeteranUserFormalMilitarySchoolID
									FROM @SchoolTVP)

						UPDATE VeteranUserFormalMilitarySchool  
							SET VeteranUserFormalMilitarySchool.SchoolName = a.SchoolName
								,VeteranUserFormalMilitarySchool.HonorID=a.HonorID							
						FROM @SchoolTVP a where a.VeteranUserFormalMilitarySchoolID
						=VeteranUserFormalMilitarySchool.VeteranUserFormalMilitarySchoolID

						INSERT INTO VeteranUserFormalMilitarySchool
								(VeteranUserFormalMilitarySchoolID,
									VeteranUserMilitaryServiceID,
									SchoolName,
									HonorID)
						SELECT VeteranUserFormalMilitarySchoolID,
								@VeteranUserMilitaryServiceID,
								SchoolName,
								HonorID
							FROM @SchoolTVP 
							WHERE VeteranUserFormalMilitarySchoolID 
								NOT IN (SELECT VeteranUserFormalMilitarySchoolID
									 FROM VeteranUserFormalMilitarySchool WITH(NOLOCK)
										 WHERE VeteranUserMilitaryServiceID=@VeteranUserMilitaryServiceID)

				
						SET IDENTITY_INSERT VeteranUserFormalMilitarySchool OFF		
					
						--Table VeteranUserProfessionalMilitarySchool
					
						SET IDENTITY_INSERT VeteranUserProfessionalMilitarySchool ON

						DELETE VeteranUserProfessionalMilitarySchool WHERE 
								VeteranUserProfessionalMilitarySchoolID NOT IN (SELECT VeteranUserProfessionalMilitarySchoolID
									FROM @ProfessionalSchoolTVP)

						UPDATE VeteranUserProfessionalMilitarySchool  
							SET VeteranUserProfessionalMilitarySchool.CourseName = a.CourseName							
						FROM @ProfessionalSchoolTVP a where a.VeteranUserProfessionalMilitarySchoolID
						=VeteranUserProfessionalMilitarySchool.VeteranUserProfessionalMilitarySchoolID

						INSERT INTO VeteranUserProfessionalMilitarySchool
							(	VeteranUserProfessionalMilitarySchoolID,
								VeteranUserMilitaryServiceID,
								CourseName)
						SELECT VeteranUserProfessionalMilitarySchoolID,
								@VeteranUserMilitaryServiceID,
								CourseName
							FROM @ProfessionalSchoolTVP where VeteranUserProfessionalMilitarySchoolID
								NOT IN (SELECT VeteranUserProfessionalMilitarySchoolID
								 FROM VeteranUserProfessionalMilitarySchool WITH(NOLOCK)
									 WHERE VeteranUserMilitaryServiceID=@VeteranUserMilitaryServiceID)

						SET IDENTITY_INSERT VeteranUserProfessionalMilitarySchool OFF
						-- --Table VeteranUserMilitaryCertificates
						
						SET IDENTITY_INSERT VeteranUserMilitaryCertificates ON

						DELETE VeteranUserMilitaryCertificates WHERE 
							VeteranUserMilitaryCertificatesID NOT IN (SELECT VeteranUserMilitaryCertificatesID
								FROM @CertificatesTVP)

						UPDATE VeteranUserMilitaryCertificates  
							SET VeteranUserMilitaryCertificates.CertificateName = a.CertificateName							
						FROM @CertificatesTVP a where a.VeteranUserMilitaryCertificatesID
						=VeteranUserMilitaryCertificates.VeteranUserMilitaryCertificatesID

						INSERT INTO VeteranUserMilitaryCertificates
							(	VeteranUserMilitaryCertificatesID,
								VeteranUserMilitaryServiceID,
								CertificateName)
						SELECT VeteranUserMilitaryCertificatesID,
							@VeteranUserMilitaryServiceID,
							CertificateName
							FROM @CertificatesTVP where VeteranUserMilitaryCertificatesID
								NOT IN (SELECT VeteranUserMilitaryCertificatesID
									 FROM VeteranUserMilitaryCertificates WITH(NOLOCK)
										 WHERE VeteranUserMilitaryServiceID=@VeteranUserMilitaryServiceID)
						
						SET IDENTITY_INSERT VeteranUserMilitaryCertificates OFF


				


				END			
			END	
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

