CREATE PROCEDURE [Usp_Get_GetXML]
-- =============================================
-- Author: Sandip Patel
-- Parameters    : Exec [Usp_Get_GetXML]
-- =============================================
@UserID int = 0 
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
           
          

                                                
                                                SELECT CONVERT(XML,N'<?xml version="1.0" encoding="UTF-16"?>
                                                <Response> 
                                                                <Ip>x.x.x.x</Ip>
                                                                <CountryCode>CA</CountryCode> 
                                                                <CountryName>Canada</CountryName>
                                                                <RegionCode>QC</RegionCode> 
                                                                <RegionName>Québec</RegionName> 
                                                                <City>Dorval</City> 
                                                                <ZipCode>h9p1j3</ZipCode> 
                                                                <Latitude>45.45000076293945</Latitude> 
                                                                <Longitude>-73.75</Longitude> 
                                                                <MetroCode></MetroCode> 
                                                                <AreaCode></AreaCode> 
                                                </Response>')



         END TRY
         BEGIN CATCH
             EXEC dbo.Usp_Errorhandling;
         END CATCH;
     END;

GO

