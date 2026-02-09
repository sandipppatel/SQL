CREATE PROCEDURE [Beta_Usp_GetAll_SIACWSTshirtOrderMaster]
-- =============================================
-- Author		: Apeksha Patel
-- Create date	: 09-July-2020
-- Description	: Get All SIACWS2020 Tshirt order master
--Parameters	: Exec [Beta_Usp_GetAll_SIACWSTshirtOrderMaster]  @MediaMasterID = 88
-- =============================================
@MediaMasterID int = 0
AS
     BEGIN
         SET NOCOUNT ON;

		 IF @MediaMasterID <=0
		 BEGIN
		 SET @MediaMasterID=193
		 END;

         BEGIN TRY
             WITH tmp
                  AS (SELECT ROW_NUMBER() OVER(PARTITION BY CONVERT(DateTime, SCTM.CreatedDate,103) ORDER BY (CONVERT(DateTime, SCTM.CreatedDate,103))DESC) AS rownum,
                             SCTM.SiacwsTshirtOrderMasterID,
                             SCTM.Name,
							 SCTM.FirstName,
							 SCTM.LastName,
                             SCTM.Email,
                             SCTM.Phone,
                             SCTM.Size,
                             SCTM.Color,
                             SCTM.Address,
                             SCTM.ZIPCode,
                             SCTM.CityName,
                             SCTM.StateName			,
                             --,CityName = (SELECT  ZM.CityName FROM vw_ZIPCodeMasterDetail ZM WITH (NOLOCK) WHERE ZIPCode like SCTM.ZIPCode+'%')
                             --,StateName = (SELECT  ZM.StateName FROM vw_ZIPCodeMasterDetail ZM WITH (NOLOCK) WHERE ZIPCode like SCTM.ZIPCode+'%')
                             --SCTM.CreatedDate,
							 CONVERT(DateTime, SCTM.CreatedDate,103) As CreatedDate,
                             SCTM.Organization,
							 SCTM.ComplimentaryGiftOptions,
                             SCTMT.Name AS SecondName,
                             SCTMT.Email AS SecondEmail,
                             SCTMT.Phone AS SecondPhone,
                             SCTMT.Size AS SecondSize,
                             SCTMT.Color AS SecondColor,
                             SCTMT.Address AS SecondAddress,
                             SCTMT.ZIPCode AS SecondZIPCode			,
                             --,SecondCityName = (SELECT  ZM.CityName FROM vw_ZIPCodeMasterDetail ZM WITH (NOLOCK) WHERE ZIPCode like SCTMT.ZIPCode+'%')
                             --,SecondStateName = (SELECT  ZM.StateName FROM vw_ZIPCodeMasterDetail ZM WITH (NOLOCK) WHERE ZIPCode like SCTMT.ZIPCode+'%')
                             SCTMT.CityName AS SecondCityName,
                             SCTMT.StateName AS SecondStateName,
                             SCTMT.Organization AS SecondOrganization,
                             COUNT(1) OVER() AS TotalCount,
							 MM.Title as EventName,
							  SCTMT.ComplimentaryGiftOptions as SecondComplimentaryGiftOptions
							  ,SCTMT.FirstName as SecondFirstName
							  ,SCTMT.LastName as SecondLastName

                      FROM SiaCwsTshirtOrderMaster SCTM WITH (NOLOCK)
                           LEFT JOIN SiaCwsTshirtOrderTxn SCTMT WITH (NOLOCK) ON SCTMT.SiacwsTshirtOrderMasterID = SCTM.SiacwsTshirtOrderMasterID
						   LEFT JOIN MediaMaster MM WITH (NOLOCK) ON SCTM.MedimasterID=MM.MediaMasterID 
                      WHERE SCTM.IsActive = 1 and SCTM.MedimasterID=@MediaMasterID and (SCTM.TenantMasterId= 0 or SCTM.TenantMasterId is null)) 
                  SELECT SiacwsTshirtOrderMasterID,
                         Name,
						 FirstName,
						LastName,
                         Email,
                         Phone,
                         Size,
                         Color,
                         Address,
                         ZIPCode,
                         CityName,
                         StateName,
                         CreatedDate,
                         Organization,
						 ComplimentaryGiftOptions,
                         SecondName,
						  SecondFirstName,
						SecondLastName,
                         SecondEmail,
                         SecondPhone,
                         SecondSize,
                         SecondColor,
                         SecondAddress,
                         SecondZIPCode,
                         SecondCityName,
                         SecondStateName,
                         SecondOrganization,
                      TotalCount,
						 EventName,
						 						 SecondComplimentaryGiftOptions
									
						
                FROM tmp
                  WHERE rownum = 1 
				  ORDER BY CreatedDate DESC

             --SELECT  
             --SCTM.SiacwsTshirtOrderMasterID
             --,SCTM.Name
             --,SCTM.Email
    --,SCTM.Phone
             --,SCTM.Size
             --,SCTM.Color
             --,SCTM.Address
             --,SCTM.ZIPCode
             --,CityName = (SELECT  ZM.CityName FROM vw_ZIPCodeMasterDetail ZM WITH (NOLOCK) WHERE ZIPCode like SCTM.ZIPCode+'%')
 --,StateName = (SELECT  ZM.StateName FROM vw_ZIPCodeMasterDetail ZM WITH (NOLOCK) WHERE ZIPCode like SCTM.ZIPCode+'%')
             --,SCTM.CreatedDate
             --,SCTM.Organization
             --,SCTMT.Name  AS SecondName
             --,SCTMT.Email AS SecondEmail
             --,SCTMT.Phone AS SecondPhone
             --,SCTMT.Size AS SecondSize
             --,SCTMT.Color AS SecondColor
             --,SCTMT.Address  AS SecondAddress
             --,SCTMT.ZIPCode AS SecondZIPCode
             --,SecondCityName = (SELECT  ZM.CityName FROM vw_ZIPCodeMasterDetail ZM WITH (NOLOCK) WHERE ZIPCode like SCTMT.ZIPCode+'%')
             --,SecondStateName = (SELECT  ZM.StateName FROM vw_ZIPCodeMasterDetail ZM WITH (NOLOCK) WHERE ZIPCode like SCTMT.ZIPCode+'%')
             --,SCTMT.Organization AS SecondOrganization
             -- ,COUNT(1) OVER() AS TotalCount
             --FROM SiaCwsTshirtOrderMaster SCTM WITH(NOLOCK)
             --LEFT JOIN SiaCwsTshirtOrderTxn SCTMT WITH(NOLOCK) ON SCTMT.SiacwsTshirtOrderMasterID = SCTM.SiacwsTshirtOrderMasterID
             --where SCTM.IsActive = 1
             --ORDER BY SCTM.CreatedDate DESC
			
			
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

